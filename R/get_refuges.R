get_refuge_units <- function() {
  fwsunitr::get_unit(type = "refuge")
}

#' Get the refuge name / unit code crosswalk from the FWS Unit API
#'
#' Retrieves current national wildlife refuge units from the FWS Unit REST API
#' via the \pkg{fwsunitr} package and returns a crosswalk suitable for the
#' `crosswalk` argument of [get_species_list()] and [download_species_list()],
#' or as a live alternative to the bundled [refuges] dataset.
#'
#' @details
#' Uses the automatically installed \pkg{fwsunitr} package. The returned
#' `refuge_code` values are the unit (cost center) codes the NWRSpecies API
#' expects as `RefugeCode`. `region_number` is derived from a Unit API region
#' code such as `R0007`. The live crosswalk can change independently of the
#' bundled [refuges] snapshot. Save the returned crosswalk with an analysis
#' if reproducible name-to-code resolution is important.
#'
#' @return A tibble with columns `refuge_code`, `refuge_name`, and
#'   `region_number`.
#' @export
#'
#' @examples
#' \dontrun{
#' get_refuges()
#' get_species_list(refuge_name = "Kenai", crosswalk = get_refuges())
#' }
get_refuges <- function() {
  units <- get_refuge_units()
  required <- c("unit_code", "unit_name", "region_code")
  if (!is.data.frame(units) || !all(required %in% names(units))) {
    rlang::abort(
      paste0(
        "The FWS Unit API returned an unexpected refuge schema. Required ",
        "columns are: ", paste(required, collapse = ", ")
      ),
      class = "nwrspeciesr_schema_error",
      call = rlang::caller_env()
    )
  }
  region_number <- suppressWarnings(
    as.integer(sub("^R0*([0-9]+)$", "\\1", units$region_code))
  )
  malformed_region <- !is.na(units$region_code) & is.na(region_number)
  if (any(malformed_region)) {
    rlang::abort(
      "The FWS Unit API returned malformed region codes.",
      class = "nwrspeciesr_schema_error",
      call = rlang::caller_env()
    )
  }
  tibble::tibble(
    refuge_code = units$unit_code,
    refuge_name = units$unit_name,
    region_number = region_number
  )
}
