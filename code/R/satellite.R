# Aerial imagery for the Evidence page case studies. All sources are public
# and keyless: USDA NAIP through the Microsoft Planetary Computer STAC API, and
# LINZ aerial surveys from the nz-imagery AWS Open Data bucket.

naip_search_url <- "https://planetarycomputer.microsoft.com/api/stac/v1/search"
naip_token_url <- paste0(
  "https://planetarycomputer.microsoft.com/api/sas/v1/token/naip"
)
linz_bucket_url <- "https://nz-imagery.s3.ap-southeast-2.amazonaws.com"

#' Build a projected frame template centered on a site.
#' @param center_lon,center_lat Frame center in WGS84 degrees.
#' @param width_m,height_m Frame size on the ground in meters.
#' @param crs Metric output CRS (UTM for US sites, NZTM for Auckland).
#' @param resolution_m Ground size of one output pixel.
#' @return An empty SpatRaster that every year of the site is resampled to,
#'   so frames align pixel for pixel across years.
frame_template <- function(
  center_lon, center_lat, width_m, height_m, crs, resolution_m
) {
  center <- terra::vect(cbind(center_lon, center_lat), crs = "EPSG:4326")
  xy <- terra::crds(terra::project(center, crs))
  extent <- terra::ext(
    xy[1] - width_m / 2, xy[1] + width_m / 2,
    xy[2] - height_m / 2, xy[2] + height_m / 2
  )
  terra::rast(extent, resolution = resolution_m, crs = crs, nlyrs = 3)
}

#' Return the UTM CRS code for a US longitude (northern hemisphere).
utm_crs <- function(lon) {
  paste0("EPSG:326", sprintf("%02d", floor((lon + 180) / 6) + 1))
}

#' Return the frame bounding box in WGS84, for STAC searches.
template_bbox_wgs84 <- function(template) {
  outline <- terra::as.polygons(terra::ext(template),
    crs = terra::crs(template))
  as.vector(terra::ext(terra::project(outline, "EPSG:4326")))[c(1, 3, 2, 4)]
}

#' Find NAIP items that intersect a frame in one year and state.
#' @param bbox WGS84 bounding box (xmin, ymin, xmax, ymax).
#' @param year Survey year.
#' @param state Two-letter lowercase state code; NAIP tiles near borders are
#'   published once per state, so one state's survey is used for consistency.
#' @return A data frame of item ids, acquisition dates, ground sample
#'   distance and unsigned image URLs.
search_naip_items <- function(bbox, year, state) {
  body <- jsonlite::toJSON(list(
    collections = list("naip"), bbox = bbox, limit = 100,
    datetime = sprintf("%d-01-01T00:00:00Z/%d-12-31T23:59:59Z", year, year)
  ), auto_unbox = TRUE)
  handle <- curl::new_handle(
    post = TRUE, postfields = body,
    httpheader = "Content-Type: application/json"
  )
  response <- curl::curl_fetch_memory(naip_search_url, handle)
  if (response$status_code != 200) stop("NAIP search failed for ", year)
  features <- jsonlite::fromJSON(
    rawToChar(response$content), simplifyVector = FALSE
  )$features
  items <- do.call(rbind, lapply(features, function(feature) {
    data.frame(
      item_id = feature$id,
      acquired = substr(feature$properties$datetime, 1, 10),
      gsd_m = feature$properties$gsd,
      image_url = feature$assets$image$href,
      stringsAsFactors = FALSE
    )
  }))
  if (is.null(items)) return(items)
  items[startsWith(items$item_id, paste0(state, "_")), ]
}

#' Append a Planetary Computer read token to NAIP blob URLs.
#' Tokens are anonymous and short lived; they are never stored.
sign_naip_urls <- function(urls) {
  token <- jsonlite::fromJSON(naip_token_url)$token
  paste0(urls, "?", token)
}

# LINZ publishes tiles named by the NZTopo50 sheet grid (24 km by 36 km
# sheets, lettered north to south, skipping I and O). Each sheet is split
# into 1:1000 tiles of 480 m by 720 m, named <sheet>_1000_<row><col>.
topo50_rows <- c(
  "AS", "AT", "AU", "AV", "AW", "AX", "AY", "AZ", "BA", "BB", "BC", "BD",
  "BE", "BF", "BG", "BH", "BJ", "BK", "BL", "BM", "BN", "BP", "BQ", "BR",
  "BS", "BT", "BU", "BV", "BW", "BX", "BY", "BZ", "CA", "CB", "CC", "CD",
  "CE", "CF", "CG", "CH", "CJ", "CK"
)

#' List the LINZ 1:1000 tile names that cover an NZTM template.
linz_tile_names <- function(template) {
  extent <- as.vector(terra::ext(template))
  xs <- seq(extent[["xmin"]], extent[["xmax"]], by = 240)
  ys <- seq(extent[["ymin"]], extent[["ymax"]], by = 360)
  points <- expand.grid(x = c(xs, extent[["xmax"]] - 1),
    y = c(ys, extent[["ymax"]] - 1))
  sheet_col <- floor((points$x - 988000) / 24000)
  sheet_row <- floor((6234000 - points$y) / 36000)
  sheet_left <- 988000 + sheet_col * 24000
  sheet_top <- 6234000 - sheet_row * 36000
  tile_row <- floor((sheet_top - points$y) / 720) + 1
  tile_col <- floor((points$x - sheet_left) / 480) + 1
  unique(sprintf("%s%02d_1000_%02d%02d", topo50_rows[sheet_row + 1],
    sheet_col, tile_row, tile_col))
}

#' Find LINZ tiles for a frame in one survey collection.
#' @param collection_path Survey path in the bucket, for example
#'   "auckland/auckland_2017_0.075m/rgb/2193".
#' @param template NZTM frame template.
#' @return A data frame of tile ids, capture dates and image URLs.
search_linz_items <- function(collection_path, template) {
  base_url <- paste(linz_bucket_url, collection_path, sep = "/")
  do.call(rbind, lapply(linz_tile_names(template), function(tile) {
    # Surveys cover different areas; a missing tile is expected, not fatal.
    item <- tryCatch(
      suppressWarnings(jsonlite::fromJSON(paste0(base_url, "/", tile,
        ".json"))),
      error = function(error) NULL
    )
    if (is.null(item)) return(NULL)
    data.frame(
      item_id = tile,
      acquired = substr(item$properties$start_datetime, 1, 10),
      gsd_m = as.numeric(sub(".*_([0-9.]+)m/.*", "\\1", collection_path)),
      image_url = paste0(base_url, "/", tile, ".tiff"),
      stringsAsFactors = FALSE
    )
  }))
}

#' Choose the coarsest COG overview that is still finer than the frame.
#' Overview k of a COG has a pixel size of about source_gsd * 2^(k + 1), so
#' reading it avoids downloading 7.5 cm LINZ pixels for a 0.75 m frame.
#' @return A GDAL open option string, or NULL to read full resolution.
overview_option <- function(source_gsd, resolution_m) {
  level <- floor(log2(resolution_m / source_gsd)) - 1
  if (level < 0) return(NULL)
  paste0("OVERVIEW_LEVEL=", level)
}

#' Read remote Cloud Optimized GeoTIFFs and resample them onto a template.
#' Only the bytes inside the frame are fetched, through GDAL's /vsicurl/.
#' @param urls Readable image URLs (signed where required).
#' @param template Frame template from frame_template().
#' @param source_gsd Ground sample distance of the source in meters.
#' @return A three-band RGB SpatRaster aligned to the template.
crop_frame <- function(urls, template, source_gsd) {
  open_option <- overview_option(source_gsd, terra::res(template)[1])
  pieces <- lapply(urls, function(url) {
    image <- terra::rast(paste0("/vsicurl/", url), opts = open_option)[[1:3]]
    outline <- terra::project(terra::as.polygons(terra::ext(template),
      crs = terra::crs(template)), terra::crs(image))
    window <- terra::intersect(terra::ext(image), terra::ext(outline))
    if (is.null(window)) return(NULL)
    terra::project(terra::crop(image, window), template, method = "bilinear")
  })
  pieces <- Filter(Negate(is.null), pieces)
  if (length(pieces) == 0) stop("No imagery overlaps the frame.")
  if (length(pieces) == 1) return(pieces[[1]])
  terra::mosaic(terra::sprc(pieces), fun = "first")
}

#' Write a frame as a web-ready WebP image.
#' A 1 to 99 percentile stretch per band evens out exposure differences
#' between survey years without changing what is on the ground.
#' @param frame RGB SpatRaster from crop_frame().
#' @param destination Output .webp path.
#' @param quality WebP quality from 1 to 100.
write_web_frame <- function(frame, destination, quality = 78) {
  stretched <- terra::stretch(frame, minq = 0.01, maxq = 0.99)
  values <- terra::as.array(stretched) / 255
  values[is.na(values)] <- 0
  image <- magick::image_read(values)
  dir.create(dirname(destination), recursive = TRUE, showWarnings = FALSE)
  magick::image_write(image, destination, format = "webp", quality = quality)
  invisible(destination)
}

#' Fetch, align and save one frame for one site and year.
#' @param site One row of data/satellite_sites.csv.
#' @param year Survey year to fetch.
#' @param linz_collection LINZ survey path (Auckland only).
#' @param raw_directory Where the aligned GeoTIFF crop is cached.
#' @param web_directory Where the WebP frame for the site is written.
#' @return One row of provenance metadata for the frame.
build_site_frame <- function(
  site, year, linz_collection = NA_character_,
  raw_directory = "data/raw/satellite",
  web_directory = "code/app/static/images/satellite"
) {
  crs <- if (site$source == "linz") "EPSG:2193" else utm_crs(site$center_lon)
  template <- frame_template(site$center_lon, site$center_lat,
    site$width_m, site$height_m, crs, site$resolution_m)
  if (site$source == "linz") {
    items <- search_linz_items(linz_collection, template)
    if (is.null(items)) {
      stop("LINZ survey ", linz_collection, " does not cover ", site$site_id)
    }
    urls <- items$image_url
  } else {
    items <- search_naip_items(template_bbox_wgs84(template), year,
      site$naip_state)
    if (is.null(items) || nrow(items) == 0) {
      stop("No NAIP items for ", site$site_id, " in ", year)
    }
    urls <- sign_naip_urls(items$image_url)
  }
  frame <- crop_frame(urls, template, min(items$gsd_m))
  raw_path <- file.path(raw_directory, site$site_id, paste0(year, ".tif"))
  dir.create(dirname(raw_path), recursive = TRUE, showWarnings = FALSE)
  terra::writeRaster(frame, raw_path, overwrite = TRUE, datatype = "INT1U")
  web_path <- file.path(web_directory,
    paste0(site$site_id, "_", year, ".webp"))
  write_web_frame(frame, web_path)
  data.frame(
    site_id = site$site_id, year = year, source = site$source,
    item_ids = paste(items$item_id, collapse = " | "),
    acquired = paste(sort(unique(items$acquired)), collapse = " | "),
    source_gsd_m = max(items$gsd_m),
    source_urls = paste(items$image_url, collapse = " | "),
    web_frame = basename(web_path),
    web_md5 = unname(tools::md5sum(web_path)),
    retrieved_utc = format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"),
    stringsAsFactors = FALSE
  )
}
