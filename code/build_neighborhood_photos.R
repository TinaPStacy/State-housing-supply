# Retrieve licensed street-level photographs and preserve source metadata.
# Run from the repository root: Rscript code/build_neighborhood_photos.R
# Commons records use its API. The Auckland photograph comes from the
# official media asset endpoint linked by the agency's news page.

.libPaths(c("renv/library", .libPaths()))
# Windows uses a different UTF-8 locale name from Linux.
if (.Platform$OS.type == "windows") {
  Sys.setlocale("LC_CTYPE", "English_United States.utf8")
}
photo_rows <- read.csv("data/neighborhood_photos.csv",
  colClasses = "character", check.names = FALSE, encoding = "UTF-8")
raw_dir <- "data/raw/neighborhood_photos"
image_dir <- "code/app/static/images/neighborhoods"
dir.create(raw_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(image_dir, recursive = TRUE, showWarnings = FALSE)

#' Read authoritative Commons metadata for one selected photograph.
#' @param file_title Exact Commons File: title.
#' @return Image metadata and the API URL used to retrieve it.
commons_photo <- function(file_title) {
  api_url <- paste0(
    "https://commons.wikimedia.org/w/api.php?action=query&titles=",
    utils::URLencode(file_title, reserved = TRUE),
    "&prop=imageinfo&iiprop=url%7Cextmetadata&iiurlwidth=1200&format=json"
  )
  response <- curl::curl_fetch_memory(api_url)
  if (response$status_code != 200) stop("Commons API request failed")
  record <- jsonlite::fromJSON(rawToChar(response$content),
    simplifyVector = FALSE)$query$pages[[1]]$imageinfo[[1]]
  if (is.null(record$thumburl)) stop("Commons image URL is missing")
  list(record = record, api_url = api_url)
}

metadata <- vector("list", nrow(photo_rows))
for (row_index in seq_len(nrow(photo_rows))) {
  photo <- photo_rows[row_index, ]
  image_url <- photo$image_url
  api_url <- ""
  original_url <- image_url
  source_description <- ""
  if (nzchar(photo$commons_title)) {
    commons <- commons_photo(photo$commons_title)
    record <- commons$record
    actual_license <- record$extmetadata$LicenseShortName$value
    if (!identical(actual_license, photo$license)) {
      stop("Review changed license for ", photo$photo_id)
    }
    image_url <- record$thumburl
    original_url <- record$url
    source_description <- record$extmetadata$ImageDescription$value
    api_url <- commons$api_url
  }
  raw_path <- file.path(raw_dir, paste0(photo$photo_id, ".jpg"))
  response <- curl::curl_fetch_memory(image_url)
  if (response$status_code != 200 ||
      !grepl("^image/jpeg", response$type)) {
    stop("Expected JPEG image for ", photo$photo_id)
  }
  writeBin(response$content, raw_path)
  if (!file.copy(raw_path, image_dir, overwrite = TRUE)) {
    stop("Could not publish ", photo$photo_id)
  }
  metadata[[row_index]] <- data.frame(
    photo_id = photo$photo_id, api_url = api_url,
    image_url = image_url, original_url = original_url,
    source_url = photo$source_url, credit = photo$credit,
    license = photo$license, license_url = photo$license_url,
    retrieved_date = as.character(Sys.Date()),
    bytes = length(response$content),
    md5 = unname(tools::md5sum(raw_path)),
    source_description = source_description
  )
}
utils::write.csv(do.call(rbind, metadata),
  file.path(raw_dir, "metadata.csv"), row.names = FALSE, fileEncoding = "UTF-8")
if (!file.copy("data/neighborhood_photos.csv", "code/app/static/data/",
    overwrite = TRUE)) stop("Could not publish photo manifest")
message("Published ", nrow(photo_rows), " street-level photographs.")
