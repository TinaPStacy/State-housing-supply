comparison <- read.csv('output/calibration/pa_benchmark_comparison.csv')
paths <- read.csv('output/calibration/pa_benchmark_paths.csv')
sensitivity <- read.csv('output/calibration/pa_benchmark_sensitivity.csv')
palette <- c(missing_middle = '#8c4f75', transit_density = '#b9cfb2',
  parking = '#f4b8d0')
labels <- c(missing_middle = 'Missing middle',
  transit_density = 'Transit density', parking = 'Parking reform')
ink <- '#303750'
dir.create('output/calibration/figures', recursive = TRUE,
  showWarnings = FALSE)

png('output/calibration/figures/pa_scenario_comparison.png',
  width = 1600, height = 950, res = 150)
par(mar = c(6, 10, 5, 3), bg = 'white', fg = ink, col.axis = ink,
  col.lab = ink, cex = 1.15)
maximum <- max(comparison$additional_net_homes)
plot(NA, xlim = c(0, maximum * 1.08), ylim = c(0.5, 3.5),
  xlab = 'Additional net homes by the end of 2031', ylab = '',
  yaxt = 'n', bty = 'n', main = 'Pennsylvania: separate reform scenarios',
  sub = 'Conditional scenario ranges, not confidence intervals')
abline(v = axTicks(1), col = '#e4e5e9', lwd = 1)
for (index in seq_along(labels)) {
  scenario <- names(labels)[index]
  rows <- comparison[comparison$scenario == scenario, ]
  low <- rows$additional_net_homes[rows$setting == 'low']
  high <- rows$additional_net_homes[rows$setting == 'high']
  central <- rows$additional_net_homes[rows$setting == 'central']
  vertical <- 4 - index
  segments(low, vertical, high, vertical, lwd = 7,
    col = palette[scenario])
  points(central, vertical, pch = 21, bg = palette[scenario],
    col = ink, cex = 1.8)
  text(central, vertical + 0.22,
    format(round(central / 100) * 100, big.mark = ',', trim = TRUE),
    adj = c(0, 0.5), cex = 0.95)
}
axis(2, at = 1:3, labels = rev(labels), las = 1, tick = FALSE)
mtext('Each reform is compared with the same baseline; do not add them.',
  side = 3, line = 0.5, cex = 0.85)
dev.off()

png('output/calibration/figures/pa_assumption_sensitivity.png',
  width = 1700, height = 1800, res = 160)
par(mfrow = c(3, 1), mar = c(5, 13, 3, 2), bg = 'white',
  fg = ink, col.axis = ink, col.lab = ink, cex = 1.05)
for (scenario in names(labels)) {
  rows <- sensitivity[sensitivity$scenario == scenario, ]
  ranges <- lapply(split(rows, rows$parameter), function(values) {
    data.frame(parameter = values$parameter[1],
      minimum = min(values$additional_net_homes),
      maximum = max(values$additional_net_homes),
      central = values$central_additional_net_homes[1])
  })
  ranges <- do.call(rbind, ranges)
  ranges$span <- ranges$maximum - ranges$minimum
  ranges <- head(ranges[order(ranges$span, decreasing = TRUE), ], 5)
  ranges <- ranges[nrow(ranges):1, ]
  plot(NA, xlim = range(c(0, ranges$maximum)) * c(1, 1.08),
    ylim = c(0.5, nrow(ranges) + 0.5),
    xlab = 'Additional net homes, changing one input at a time',
    ylab = '', yaxt = 'n', bty = 'n', main = labels[scenario])
  abline(v = axTicks(1), col = '#e4e5e9')
  segments(ranges$minimum, seq_len(nrow(ranges)), ranges$maximum,
    seq_len(nrow(ranges)), lwd = 10, col = palette[scenario])
  abline(v = ranges$central[1], lty = 2, col = ink)
  axis(2, at = seq_len(nrow(ranges)),
    labels = gsub('_', ' ', ranges$parameter), las = 1, tick = FALSE)
}
dev.off()

central_paths <- paths[paths$setting == 'central', ]
baseline <- central_paths[central_paths$scenario == 'missing_middle', ]
png('output/calibration/figures/pa_baseline_and_scenarios.png',
  width = 1600, height = 1000, res = 150)
par(mar = c(5, 6, 5, 2), bg = 'white', fg = ink,
  col.axis = ink, col.lab = ink, cex = 1.1)
plot(baseline$calendar_year, baseline$baseline_additions, type = 'n',
  ylim = c(0, max(central_paths$baseline_additions +
    central_paths$additional_net_homes) * 1.08),
  xlab = 'Year end', ylab = 'Net homes added since the start of 2027',
  bty = 'n', main = 'Pennsylvania housing additions over five full years')
abline(h = axTicks(2), col = '#e4e5e9')
lines(baseline$calendar_year, baseline$baseline_additions,
  col = ink, lwd = 2, lty = 2)
for (scenario in names(labels)) {
  rows <- central_paths[central_paths$scenario == scenario, ]
  lines(rows$calendar_year,
    rows$baseline_additions + rows$additional_net_homes,
    col = palette[scenario], lwd = 3)
}
legend('topleft', c('Baseline', labels),
  col = c(ink, palette), lwd = c(2, 3, 3, 3), lty = c(2, 1, 1, 1),
  bty = 'n', cex = 0.9)
mtext('Central planning assumptions; separate reforms, not a package.',
  side = 3, line = 0.5, cex = 0.85)
dev.off()
