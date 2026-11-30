###############################################################################
# Set up redistricting simulation for `IA_cd_2000`
# © ALARM Project, August 2025
###############################################################################

cli_process_start("Creating {.cls redist_map} object for {.pkg IA_cd_2000}")

# Iowa plans are built from whole counties and use a strict population
# tolerance consistent with the other Iowa decades.
map <- redist_map(
    ia_shp,
    pop_tol = 0.0001,
    existing_plan = cd_2000,
    adj = ia_shp$adj
)

attr(map, "analysis_name") <- "IA_2000"
map$state <- "IA"

write_rds(map, "data-out/IA_2000/IA_cd_2000_map.rds", compress = "xz")
cli_process_done()
