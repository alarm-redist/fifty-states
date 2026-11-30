###############################################################################
# Download and prepare data for `IA_cd_2000` analysis
# © ALARM Project, August 2025
###############################################################################

suppressMessages({
    library(dplyr)
    library(readr)
    library(sf)
    library(redist)
    library(geomander)
    library(baf)
    library(cli)
    library(here)
    devtools::load_all() # load utilities
})

# Download necessary files for analysis -----
cli_process_start("Downloading files for {.pkg IA_cd_2000}")

path_data <- download_redistricting_file("IA", "data-raw/IA", year = 2000)

cli_process_done()

# Compile raw data into a final shapefile for analysis -----
shp_path <- "data-out/IA_2000/shp_vtd.rds"
perim_path <- "data-out/IA_2000/perim.rds"

if (!file.exists(here(shp_path))) {
    cli_process_start("Preparing {.strong IA} shapefile")

    ia_shp <- read_csv(here(path_data), col_types = cols(GEOID = "c")) %>%
        mutate(state = as.character(state)) %>%
        join_vtd_shapefile(year = 2000) %>%
        st_transform(EPSG$IA)

    ia_shp <- ia_shp %>%
        rename(muni = place) %>%
        mutate(county_muni = if_else(is.na(muni), county, str_c(county, muni))) %>%
        relocate(muni, county_muni, cd_1990, cd_2000, .after = county)

    # Iowa congressional districts must not split counties. Aggregate to
    # county units before constructing the redistricting map, as in the other
    # Iowa decades.
    stopifnot(
        all(count(ia_shp, county, cd_1990) %>% count(county) %>% pull(n) == 1L),
        all(count(ia_shp, county, cd_2000) %>% count(county) %>% pull(n) == 1L)
    )
    tally_cols <- names(ia_shp)[
        grepl("^(pop|vap)(_|$)|^(ndv|nrv)$", names(ia_shp))
    ]
    ia_shp <- ia_shp %>%
        group_by(state, county) %>%
        summarize(
            cd_1990 = first(cd_1990),
            cd_2000 = first(cd_2000),
            across(all_of(tally_cols), sum),
            .groups = "drop"
        )

    stopifnot(nrow(ia_shp) == 99L)

    redistmetrics::prep_perims(
        shp = ia_shp,
        perim_path = here(perim_path)
    ) %>%
        invisible()

    if (requireNamespace("rmapshaper", quietly = TRUE)) {
        ia_shp <- rmapshaper::ms_simplify(
            ia_shp,
            keep = 0.05,
            keep_shapes = TRUE
        ) %>%
            suppressWarnings()
    }

    ia_shp <- st_make_valid(ia_shp)
    ia_shp$adj <- redist.adjacency(ia_shp)

    write_rds(ia_shp, here(shp_path), compress = "gz")
    cli_process_done()
} else {
    ia_shp <- read_rds(here(shp_path))
    cli_alert_success("Loaded {.strong IA} shapefile")
}
