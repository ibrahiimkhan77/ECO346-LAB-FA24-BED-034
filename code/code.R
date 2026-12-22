# ECO346 Part II: W2 (Robinson) and D1 (domestic remittances), FA24-BED-034
# Run from the repository root:  Rscript code/part2.R
# DO NOT RUN before the prediction form has been submitted.

library(sf)
library(dplyr)
library(readr)
library(ggplot2)
library(classInt)
library(patchwork)

dir.create("figures", showWarnings = FALSE)
base_url <- "https://raw.githubusercontent.com/rafi-amiruddin/DVTE/main/data/"

# ---- W2: Equal Earth beside Robinson, remittances 2023 -----------------------
wb_url <- paste0(base_url, "external/wb_remittances_raw/API_BX.TRF.PWKR.DT.GD.ZS_DS2_en_csv_v2_11345.csv")
raw <- read_csv(wb_url, skip = 4, show_col_types = FALSE, name_repair = "minimal")
raw <- raw[, names(raw) != ""]
values_2023 <- data.frame(code = raw$`Country Code`, remit = raw$`2023`)

map_file <- tempfile(fileext = ".gpkg")
download.file(paste0(base_url, "geo/world_ne110.gpkg"), map_file, mode = "wb")
world <- st_read(map_file, quiet = TRUE)
world$ISO_A3_EH <- ifelse(world$ADMIN == "Kosovo", "XKX", world$ISO_A3_EH)

world <- world |>
  filter(CONTINENT != "Antarctica") |>
  left_join(values_2023, by = c("ISO_A3_EH" = "code"))

colour_limits <- range(world$remit, na.rm = TRUE)

world_map <- function(crs, projection_name) {
  ggplot(st_transform(world, crs)) +
    geom_sf(aes(fill = remit), colour = "white", linewidth = 0.1) +
    scale_fill_distiller(palette = "YlGnBu", direction = 1, transform = "sqrt",
                         limits = colour_limits, breaks = c(0.1, 1, 2.5, 5, 10, 20, 30),
                         na.value = "grey85", name = "Remittances received (% of GDP)") +
    labs(title = projection_name) +
    theme_void() +
    theme(legend.position = "bottom", legend.key.width = unit(1.6, "cm"))
}

figure_w2 <- (world_map(8857, "Equal Earth") | world_map("+proj=robin", "Robinson")) +
  plot_layout(guides = "collect") +
  plot_annotation(title = "Personal remittances received (% of GDP), 2023",
                  caption = "Source: World Bank WDI; Natural Earth. Gray = no data. Antarctica omitted.") &
  theme(legend.position = "bottom")
ggsave("figures/w2_equal_earth_vs_robinson.svg", figure_w2, width = 14, height = 6, bg = "white")

projected_area <- function(crs) {
  as.numeric(st_area(st_transform(world, crs)))
}
world$area_robinson <- projected_area("+proj=robin")
world$area_equal_earth <- projected_area(8857)

shares_robinson <- world |>
  st_drop_geometry() |>
  group_by(CONTINENT) |>
  summarise(area = sum(area_robinson)) |>
  mutate(share = 100 * area / sum(area))
print(shares_robinson)

switzerland <- st_drop_geometry(filter(world, ISO_A3_EH == "CHE"))
cat("Switzerland area ratio, Robinson / Equal Earth:",
    sprintf("%.2f", switzerland$area_robinson / switzerland$area_equal_earth), "\n")

# ---- D1: foreign beside domestic remittances, five Fisher-Jenks classes ------
districts <- read_sf(paste0(base_url, "geo/pak_districts_pslm2019.gpkg"))
households <- read.csv(paste0(base_url, "pslm_hh_subset.csv"))

# Households with a missing value are left out of the share
weighted_share <- function(value, weight) {
  keep <- !is.na(value)
  100 * sum(weight[keep] * (value[keep] > 0)) / sum(weight[keep])
}

shares <- households |>
  group_by(dist_code) |>
  summarise(foreign = weighted_share(hh_inc_remit_for, hhweight),
            domestic = weighted_share(hh_inc_remit_dom, hhweight),
            n_households = n())

pak_crs <- "+proj=aea +lat_1=26 +lat_2=35 +lat_0=30 +lon_0=70 +datum=WGS84 +units=m"
map_data <- st_transform(left_join(districts, shares, by = "dist_code"), pak_crs)

small_districts <- filter(map_data, !is.na(n_households) & n_households < 50)
small_points <- st_sf(marker = "Fewer than 50 households",
                      geometry = st_point_on_surface(st_geometry(small_districts)))

district_map <- function(variable, title) {
  values <- map_data[[variable]]
  breaks <- classIntervals(values[!is.na(values)], n = 5, style = "fisher")$brks
  labels <- sprintf("%d: %.2f to %.2f", 1:5, breaks[1:5], breaks[2:6])
  map_data$class <- cut(values, breaks = breaks, labels = labels, include.lowest = TRUE)

  focus <- filter(st_drop_geometry(map_data), dist_code == 202)
  cat("\n", title, "\n")
  cat("Breaks:", sprintf("%.2f", breaks), "\n")
  cat("Districts with a share of exactly zero:", sum(values == 0, na.rm = TRUE), "\n")
  cat("Bahawalnagar share:", sprintf("%.2f", focus[[variable]]),
      "class:", as.integer(focus$class), "\n")

  colours <- setNames(c("#c7e9b4", "#7fcdbb", "#41b6c4", "#2c7fb8", "#253494"), labels)

  ggplot(map_data) +
    geom_sf(aes(fill = class), colour = "grey30", linewidth = 0.15, show.legend = TRUE) +
    geom_sf(data = small_points, aes(shape = marker), size = 2, stroke = 0.9) +
    scale_fill_manual(values = colours, limits = c(labels, NA), na.value = "#b3b3b3",
                      labels = function(x) ifelse(is.na(x), "not surveyed", x),
                      name = "Households receiving (%)") +
    scale_shape_manual(values = c("Fewer than 50 households" = 4), name = NULL) +
    guides(fill = guide_legend(nrow = 4, title.position = "top")) +
    labs(title = title) +
    theme_void() +
    theme(legend.position = "bottom")
}

figure_d1 <- (district_map("foreign", "Foreign remittances") |
              district_map("domestic", "Domestic remittances")) +
  plot_annotation(title = "Households receiving remittances by district, PSLM 2019-20",
                  caption = "Source: PSLM 2019-20 (survey-weighted). Albers equal-area projection.")
ggsave("figures/d1_foreign_vs_domestic.svg", figure_d1, width = 13, height = 8, bg = "white")
