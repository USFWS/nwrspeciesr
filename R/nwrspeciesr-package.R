#' nwrspeciesr: Interface to the FWS NWRSpecies Occurrence Database API
#'
#' Provides an R interface to the U.S. Fish and Wildlife Service National
#' Wildlife Refuge System species occurrence database (NWRSpecies, formerly
#' FWSpecies). Functions retrieve refuge species lists and related lookup
#' values from the public web services.
#'
#' @section Retrieving species records:
#' \itemize{
#'   \item [get_species_list()] queries the `SpeciesList/items` endpoint
#'     (paged JSON) with optional filters for region, refuge, category,
#'     occurrence, and ITIS TSN.
#'   \item [download_species_list()] queries the CSV `DownloadFile` endpoint,
#'     the documented way to retrieve all records in a single call when
#'     combined with a large `rows_per_page`.
#' }
#'
#' @section Lookup values:
#' \itemize{
#'   \item [get_species_categories()] returns valid taxonomic category names.
#'   \item [get_species_occurrences()] returns valid occurrence values.
#' }
#'
#' @section Uploading and editing records:
#' The upload functions target internal, write-enabled endpoints and require an
#' API key in `NWRSPECIES_API_KEY`. They default to the staging server at
#' `https://staging-iris.fws.gov/APPS/SpeciesAPI/` while
#' the upload API is under testing. These functions can modify NWRSpecies data;
#' review records and permissions carefully before use.
#'
#' @section Structured errors:
#' Errors use package-specific classes so callers can distinguish validation,
#' authentication, permission, conflict, schema, and transport failures with
#' [inherits()] or [rlang::catch_cnd()]. Public read requests use
#' `nwrspeciesr_api_error` for request failures and
#' `nwrspeciesr_schema_error` when the response has an unsupported shape.
#' Upload validation uses `nwrspeciesr_upload_validation_error`. Upload HTTP
#' failures use more specific subclasses when possible:
#' `nwrspeciesr_upload_auth_error`,
#' `nwrspeciesr_upload_permission_error`,
#' `nwrspeciesr_upload_not_found_error`,
#' `nwrspeciesr_upload_conflict_error`, and
#' `nwrspeciesr_upload_unprocessable_error`.
#'
#' Upload HTTP errors include `status_code` and, when the response is valid JSON,
#' `response_body` fields. Transport failures retain the original condition as
#' the `parent` condition. Do not include API keys or authenticated request
#' objects when reporting errors.
#'
#' @section Request metadata:
#' Successful network responses carry an `nwrspeciesr_request` attribute. The
#' attribute is a list containing `method`, `url`, `path`, `query`, `base_url`,
#' `status_code`, `retrieved_at` (UTC), and `package_version`. It is available
#' on returned tibbles, upload response lists, and file paths returned by
#' [download_species_list()]. API keys are not included. Dry-run results do not
#' have this attribute because no request was made.
#'
#' @section API details:
#' All functions target the public web services at
#' `https://iris.fws.gov/APPS/SpeciesAPI/api/` and require an `api_version`
#' (default "1.0"). Only the public `SpeciesListBasic` method is currently
#' available; sensitive and Draft records are never returned.
#'
#' @seealso The API documentation (Swagger) at
#'   `https://iris.fws.gov/APPS/SpeciesAPI/swagger/index.html`.
#'
"_PACKAGE"
