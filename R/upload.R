# Upload API defaults and allowed values.
.nwrs_upload_base_url <- "https://staging-iris.fws.gov/APPS/SpeciesAPI/api/"
.nwrs_upload_key_env <- "NWRSPECIES_API_KEY"
.nwrs_upload_create_batch_limit <- 50L
.nwrs_upload_replace_batch_limit <- 25L

.nwrs_upload_fields <- c(
  "refugeCode",
  "taxonCode",
  "commonNames",
  "refugeSynonyms",
  "occurrence",
  "occurrenceNote",
  "occurrenceTags",
  "origin",
  "originNote",
  "originTags",
  "abundance",
  "abundanceNote",
  "springAbundance",
  "summerAbundance",
  "fallAbundance",
  "winterAbundance",
  "springAbundanceNote",
  "summerAbundanceNote",
  "fallAbundanceNote",
  "winterAbundanceNote",
  "status",
  "refugeAccepted",
  "isSensitive",
  "sensitivityNote",
  "speciesNote",
  "refugeTags",
  "managementTags",
  "seasonalityTags",
  "priorityLevel"
)

.nwrs_upload_occurrences <- c(
  "Present",
  "Probably Present",
  "Unconfirmed",
  "Not Present In Refuge",
  "Present-Adjacent",
  "Probably Present-Adjacent",
  "Probably Present-Historical",
  "Unconfirmed-Adjacent",
  "Unconfirmed-Historical",
  "Unconfirmed-False Report",
  "Not Present In Refuge-Adjacent",
  "Not Present In Refuge-Historical",
  "Not Present In Refuge-False Report"
)
.nwrs_upload_occurrence_tags <- c("Adjacent", "Historical", "False Report")
.nwrs_upload_origins <- c(
  "Native",
  "Non-native",
  "Vagrant",
  "Origin Uncertain",
  "NonNative-Cultivated",
  "NonNative-Invasive",
  "NonNative-Noxious",
  "NonNative-Introduced",
  "Native-Cultivated",
  "Native-Restoration",
  "Native-Reintroduced",
  "Vagrant-Invasive",
  "Vagrant-Noxious",
  "Vagrant-Introduced",
  "Origin Uncertain-Cultivated",
  "Origin Uncertain-Noxious"
)
.nwrs_upload_origin_tags <- c(
  "Restoration",
  "Reintroduced",
  "Cultivated",
  "Invasive",
  "Introduced",
  "Noxious"
)
.nwrs_upload_abundance <- c(
  "Abundant",
  "Common",
  "Uncommon",
  "Occasional",
  "Rare",
  "Unknown"
)
.nwrs_upload_seasonal_abundance <- c(.nwrs_upload_abundance, "None")
.nwrs_upload_management_tags <- c(
  "Exploitation Concern",
  "Management Priority",
  "Resource of Concern",
  "Priority Resource of Concern"
)
.nwrs_upload_seasonality_tags <- c(
  "Resident",
  "Breeding Season",
  "Non-breeding Season",
  "Migratory",
  "Seasonal Occurrence Uncertain"
)
.nwrs_upload_status <- c("Draft", "InReview", "Approved")
.nwrs_upload_refuge_accepted <- c("Yes", "No", "Accepted", "Undecided")
.nwrs_upload_sensitive <- c("Yes", "No")

.nwrs_upload_evidence_fields <- tibble::tibble(
  field = c(
    "speciesId", "refugeCode", "taxonCode", "url",
    "observationDate", "datePrecisionId", "visualReport",
    "auralReport", "specimen", "photograph", "audioRecording",
    "videoRecording", "other", "comments"
  ),
  type = c(
    "numeric", "character", "numeric", "character",
    "ISO date string", "integer", rep("logical", 7L), "character"
  ),
  allowed_values = c(
    "", "", "", "http(s) URL; maximum 256 characters",
    "YYYY-MM-DD", "1 through 7", rep("TRUE or FALSE", 7L), ""
  ),
  notes = c(
    "Use speciesId, or use refugeCode and taxonCode together.",
    "Use with taxonCode when speciesId is omitted.",
    "Use with refugeCode when speciesId is omitted.",
    "Required evidence source URL.",
    "Required observation date.",
    "Required date precision identifier.",
    rep("At least one evidence type must be TRUE.", 7L),
    "Optional explanatory comments."
  )
)

nwrs_upload_abort <- function(
  message,
  class = "nwrspeciesr_upload_validation_error"
) {
  rlang::abort(message, class = class, call = rlang::caller_env())
}

nwrs_upload_check_dry_run <- function(dry_run) {
  if (
    !is.logical(dry_run) ||
      length(dry_run) != 1L ||
      is.na(dry_run)
  ) {
    nwrs_upload_abort("`dry_run` must be a single non-missing logical value.")
  }
  invisible(dry_run)
}

nwrs_upload_key <- function(api_key) {
  if (is.null(api_key)) {
    api_key <- Sys.getenv(.nwrs_upload_key_env, unset = "")
  }
  if (
    !is.character(api_key) ||
      length(api_key) != 1L ||
      is.na(api_key) ||
      !nzchar(api_key)
  ) {
    nwrs_upload_abort(
      sprintf(
        "An API key is required. Supply `api_key` or set `%s`.",
        .nwrs_upload_key_env
      ),
      "nwrspeciesr_upload_auth_error"
    )
  }
  api_key
}

nwrs_upload_response_body <- function(response) {
  tryCatch(
    httr2::resp_body_json(response, simplifyVector = TRUE),
    error = function(error) NULL
  )
}

nwrs_upload_perform <- function(request, path, base_url) {
  response <- tryCatch(
    httr2::req_perform(request),
    error = function(error) {
      rlang::abort(
        "The NWRSpecies upload API request failed.",
        class = "nwrspeciesr_upload_api_error",
        parent = error,
        call = rlang::caller_env()
      )
    }
  )
  status <- httr2::resp_status(response)
  if (status < 200L || status >= 300L) {
    error_class <- switch(
      as.character(status),
      `401` = "nwrspeciesr_upload_auth_error",
      `403` = "nwrspeciesr_upload_permission_error",
      `404` = "nwrspeciesr_upload_not_found_error",
      `409` = "nwrspeciesr_upload_conflict_error",
      `422` = "nwrspeciesr_upload_unprocessable_error",
      "nwrspeciesr_upload_api_error"
    )
    response_body <- nwrs_upload_response_body(response)
    rlang::abort(
      paste0(
        sprintf("NWRSpecies upload API returned HTTP status %s.", status),
        if (
          is.list(response_body) &&
            is.character(response_body$detail) &&
            length(response_body$detail) == 1L &&
            !is.na(response_body$detail) &&
            nzchar(response_body$detail)
        ) {
          paste0(" ", response_body$detail)
        } else {
          ""
        }
      ),
      class = error_class,
      status_code = status,
      response_body = response_body,
      call = rlang::caller_env()
    )
  }
  nwrs_set_request_metadata(
    response,
    nwrs_request_metadata(
      request,
      response,
      path = path,
      base_url = base_url
    )
  )
}

nwrs_upload_request <- function(
  method,
  path,
  body = NULL,
  api_key = NULL,
  base_url = .nwrs_upload_base_url
) {
  api_key <- nwrs_upload_key(api_key)
  if (
    !is.character(base_url) ||
      length(base_url) != 1L ||
      is.na(base_url) ||
      !nzchar(base_url)
  ) {
    nwrs_upload_abort(
      "`base_url` must be a single non-missing character value."
    )
  }

  request <- httr2::request(base_url) |>
    httr2::req_url_path_append(path) |>
    httr2::req_method(method) |>
    httr2::req_headers(
      Accept = "application/json",
      `X-Api-Key` = api_key
    ) |>
    httr2::req_error(is_error = function(response) FALSE) |>
    httr2::req_user_agent(.nwrs_user_agent) |>
    httr2::req_timeout(120)

  if (!is.null(body)) {
    request <- httr2::req_body_json(request, body, auto_unbox = TRUE)
  }
  nwrs_upload_perform(request, path = path, base_url = base_url)
}

nwrs_upload_json <- function(response) {
  body <- nwrs_upload_response_body(response)
  if (is.null(body)) {
    nwrs_upload_abort(
      "The NWRSpecies upload API returned an invalid JSON response.",
      "nwrspeciesr_upload_schema_error"
    )
  }
  nwrs_set_request_metadata(
    body,
    attr(response, "nwrspeciesr_request", exact = TRUE)
  )
}

nwrs_upload_check_scalar <- function(record, field, type = "character") {
  if (!field %in% names(record)) {
    return(invisible(NULL))
  }
  value <- record[[field]]
  valid <- switch(
    type,
    character = is.character(value) &&
      length(value) == 1L &&
      !is.na(value) &&
      nzchar(value),
    numeric = is.numeric(value) &&
      length(value) == 1L &&
      !is.na(value) &&
      is.finite(value),
    logical = is.logical(value) && length(value) == 1L && !is.na(value),
    FALSE
  )
  if (!valid) {
    nwrs_upload_abort(sprintf(
      "`%s` must be a single non-missing %s value.",
      field,
      type
    ))
  }
  invisible(NULL)
}

nwrs_upload_check_enum <- function(record, field, choices) {
  if (field %in% names(record)) {
    nwrs_upload_check_scalar(record, field)
    if (!record[[field]] %in% choices) {
      nwrs_upload_abort(sprintf(
        "Invalid `%s` value: %s. Allowed values are: %s.",
        field,
        record[[field]],
        paste(choices, collapse = ", ")
      ))
    }
  }
}

nwrs_upload_check_tags <- function(record, field, choices) {
  if (!field %in% names(record)) {
    return(invisible(NULL))
  }
  nwrs_upload_check_scalar(record, field)
  values <- trimws(strsplit(record[[field]], ",", fixed = TRUE)[[1L]])
  if (any(!nzchar(values)) || any(!values %in% choices)) {
    invalid <- values[!nzchar(values) | !values %in% choices]
    nwrs_upload_abort(
      sprintf(
        "Invalid `%s` value(s): %s.",
        field,
        paste(invalid, collapse = ", ")
      )
    )
  }
  invisible(NULL)
}

nwrs_upload_validate_record <- function(record, replace = FALSE) {
  if (
    !is.list(record) ||
      is.null(names(record)) ||
      anyNA(names(record)) ||
      any(!nzchar(names(record)))
  ) {
    nwrs_upload_abort("Each upload record must be a named list.")
  }
  unknown <- setdiff(names(record), .nwrs_upload_fields)
  if (length(unknown) > 0L) {
    nwrs_upload_abort(sprintf(
      "Unknown upload field(s): %s.",
      paste(unknown, collapse = ", ")
    ))
  }
  for (field in names(record)) {
    if (
      is.character(record[[field]]) &&
        length(record[[field]]) == 1L &&
        identical(record[[field]], "")
    ) {
      nwrs_upload_abort(sprintf(
        "`%s` must be omitted instead of empty text.",
        field
      ))
    }
  }

  nwrs_upload_check_scalar(record, "refugeCode")
  nwrs_upload_check_scalar(record, "taxonCode", "numeric")
  if (!"refugeCode" %in% names(record) || !"taxonCode" %in% names(record)) {
    nwrs_upload_abort("Upload records require `refugeCode` and `taxonCode`.")
  }
  if (record$taxonCode != floor(record$taxonCode)) {
    nwrs_upload_abort("`taxonCode` must be an integer.")
  }
  if (
    replace &&
      any(!c("status", "refugeAccepted", "isSensitive") %in% names(record))
  ) {
    nwrs_upload_abort(
      "Replacement records require `status`, `refugeAccepted`, and `isSensitive`.",
      "nwrspeciesr_upload_validation_error"
    )
  }

  nwrs_upload_check_enum(record, "occurrence", .nwrs_upload_occurrences)
  nwrs_upload_check_tags(record, "occurrenceTags", .nwrs_upload_occurrence_tags)
  nwrs_upload_check_enum(record, "origin", .nwrs_upload_origins)
  nwrs_upload_check_tags(record, "originTags", .nwrs_upload_origin_tags)
  nwrs_upload_check_enum(record, "abundance", .nwrs_upload_abundance)
  for (field in c(
    "springAbundance",
    "summerAbundance",
    "fallAbundance",
    "winterAbundance"
  )) {
    nwrs_upload_check_enum(record, field, .nwrs_upload_seasonal_abundance)
  }
  nwrs_upload_check_tags(record, "managementTags", .nwrs_upload_management_tags)
  nwrs_upload_check_tags(
    record,
    "seasonalityTags",
    .nwrs_upload_seasonality_tags
  )
  nwrs_upload_check_enum(record, "status", .nwrs_upload_status)
  nwrs_upload_check_enum(record, "refugeAccepted", .nwrs_upload_refuge_accepted)
  nwrs_upload_check_enum(record, "isSensitive", .nwrs_upload_sensitive)

  if (
    "priorityLevel" %in%
      names(record) &&
      (!is.numeric(record$priorityLevel) ||
        length(record$priorityLevel) != 1L ||
        !record$priorityLevel %in% c(1, 3) ||
        is.na(record$priorityLevel) ||
        !is.finite(record$priorityLevel))
  ) {
    nwrs_upload_abort("`priorityLevel` must be 1 or 3.")
  }
  seasons <- c(
    "springAbundance",
    "summerAbundance",
    "fallAbundance",
    "winterAbundance"
  )
  present <- seasons %in% names(record)
  if (any(present) && !all(present)) {
    nwrs_upload_abort(
      "Supply all four seasonal abundance fields or none of them."
    )
  }
  if (
    "abundance" %in%
      names(record) &&
      "occurrence" %in% names(record) &&
      !is.na(record$occurrence) &&
      !record$occurrence %in% c("Present", "Present-Adjacent")
  ) {
    nwrs_upload_abort(
      paste0(
        "`abundance` is only valid when `occurrence` is `Present` or ",
        "`Present-Adjacent`."
      )
    )
  }
  invisible(record)
}

#' Validate an NWRSpecies record payload
#'
#' Validates a named list before sending it to an NWRSpecies create or replace
#' endpoint. No network request is made and the payload is not modified. Use
#' `replace = TRUE` for a full-replacement payload; this additionally requires
#' `status`, `refugeAccepted`, and `isSensitive`.
#'
#' @param record Named list containing NWRSpecies record fields. Creation
#'   payloads require `refugeCode` and `taxonCode`.
#' @param replace Logical scalar. If `TRUE`, apply the requirements for a full
#'   replacement. Defaults to `FALSE`.
#'
#' @return `record` if validation succeeds. Otherwise, an error is
#'   raised describing the first validation problem.
#' @seealso [create_species_record()], [replace_species_record()],
#'   [upload_fields()]
#' @export
#' @examples
#' \dontrun{
#' validate_species_record(list(
#'   refugeCode = "FF02RNVO00",
#'   taxonCode = 93710
#' ))
#'
#' validate_species_record(
#'   list(
#'     refugeCode = "FF02RNVO00",
#'     taxonCode = 93710,
#'     status = "Draft",
#'     refugeAccepted = "Undecided",
#'     isSensitive = "No"
#'   ),
#'   replace = TRUE
#' )
#' }
validate_species_record <- function(record, replace = FALSE) {
  if (
    !is.logical(replace) ||
      length(replace) != 1L ||
      is.na(replace)
  ) {
    nwrs_upload_abort("`replace` must be a single non-missing logical value.")
  }
  nwrs_upload_validate_record(record, replace = replace)
  record
}

nwrs_upload_create_record <- function(record) {
  nwrs_upload_validate_record(record)
  defaults <- list(
    status = "Draft",
    refugeAccepted = "Undecided",
    isSensitive = "No",
    priorityLevel = 3
  )
  for (field in names(defaults)) {
    if (!field %in% names(record)) {
      record[[field]] <- defaults[[field]]
    }
  }
  record
}

#' Get refuges writable with the NWRSpecies upload API key
#'
#' @param api_key Character scalar. API key, or `NULL` to read
#'   `NWRSPECIES_API_KEY`.
#' @param base_url Character scalar. Upload API base URL.
#'
#' @return A tibble containing the API response.
#' @export
#' @examples
#' \dontrun{get_upload_permissions()}
get_upload_permissions <- function(
  api_key = NULL,
  base_url = .nwrs_upload_base_url
) {
  response <- nwrs_upload_request(
    "GET",
    "SpeciesUpload/permissions",
    api_key = api_key,
    base_url = base_url
  )
  body <- nwrs_upload_json(response)
  nwrs_set_request_metadata(
    nwrs_as_tibble(body),
    attr(body, "nwrspeciesr_request", exact = TRUE)
  )
}

#' Create one NWRSpecies record
#'
#' Use this function only when the refuge/taxon record does not already exist.
#' To edit an existing record, use [replace_species_record()] instead. A create
#' request for an existing record may return HTTP 409.
#'
#' @details
#' If creation returns HTTP 409, the refuge/taxon combination already exists
#' in the target environment. Do not retry creation unchanged. Confirm the
#' refuge, taxon, permissions, and `base_url`, then use [add_species_evidence()]
#' for evidence or [replace_species_record()] only with a complete replacement
#' payload. The package does not automatically retrieve an existing `speciesId`
#' from a conflict response. If the record cannot be identified or its complete
#' payload cannot be reconstructed, resolve the conflict through the API owner
#' or administrative workflow rather than sending a guessed replacement.
#'
#' `record` must be a named list using the API's camelCase field names. The
#' required fields are `refugeCode` and `taxonCode`; `taxonCode` must be an
#' integer ITIS Taxonomic Serial Number. Omitted creation fields receive these
#' defaults: `status = "Draft"`, `refugeAccepted = "Undecided"`,
#' `isSensitive = "No"`, and `priorityLevel = 3`.
#'
#' Values for enumerated fields and tag fields are case-sensitive and must use
#' the spellings listed by [upload_fields()]. Tag fields are supplied as a
#' comma-separated character string. Some fields are conditional: abundance is
#' valid only for `Present` or `Present-Adjacent` occurrence, and all four
#' seasonal abundance fields must be supplied together or omitted together.
#' Use [upload_fields()] to inspect the complete field reference.
#'
#' @param record Named list containing API field names. `refugeCode` and
#'   `taxonCode` are required; omitted creation fields receive documented API
#'   defaults.
#' @param api_key Character scalar. API key, or `NULL` to read
#'   `NWRSPECIES_API_KEY`.
#' @param base_url Character scalar. Upload API base URL.
#' @param dry_run Logical scalar. If `TRUE`, validate and return the payload
#'   without requiring an API key or making a request.
#' @return The parsed API response, including the created `speciesId`, or the
#'   validated payload when `dry_run = TRUE`.
#' @export
#' @examples
#' \dontrun{
#' create_species_record(list(refugeCode = "FF02RNVO00", taxonCode = 93710))
#' }
create_species_record <- function(
  record,
  api_key = NULL,
  base_url = .nwrs_upload_base_url,
  dry_run = FALSE
) {
  nwrs_upload_check_dry_run(dry_run)
  record <- nwrs_upload_create_record(record)
  if (dry_run) {
    return(record)
  }
  response <- nwrs_upload_request(
    "POST",
    "SpeciesUpload/records",
    body = record,
    api_key = api_key,
    base_url = base_url
  )
  nwrs_upload_json(response)
}

#' Create multiple NWRSpecies records
#'
#' Use this function only for new records. It does not edit existing records;
#' an existing refuge/taxon combination may produce an individual conflict in
#' the batch response. Use [replace_species_records()] to edit existing records.
#'
#' @details
#' Each element of `records` uses the same named-list payload as
#' [create_species_record()]. Records are validated locally before the batch
#' request. The API validates records independently, so a successful HTTP
#' response can contain both created and failed records; inspect the returned
#' `results` element for per-record outcomes.
#'
#' @param records List of named record lists. At most 50 records are allowed.
#'   The API validates records independently, so a successful response can
#'   contain both created and failed records.
#' @inheritParams create_species_record
#' @return The parsed batch response. Individual failures are returned in its
#'   `results` element; a successful HTTP response can contain failed records.
#' @export
#' @examples
#' \dontrun{
#' create_species_records(list(
#'   list(refugeCode = "FF02RNVO00", taxonCode = 93710),
#'   list(refugeCode = "FF02RNVO00", taxonCode = 93711)
#' ))
#' }
create_species_records <- function(
  records,
  api_key = NULL,
  base_url = .nwrs_upload_base_url,
  dry_run = FALSE
) {
  nwrs_upload_check_dry_run(dry_run)
  if (
    !is.list(records) ||
      length(records) == 0L ||
      length(records) > .nwrs_upload_create_batch_limit
  ) {
    nwrs_upload_abort(
      sprintf(
        "`records` must contain between 1 and %s records.",
        .nwrs_upload_create_batch_limit
      )
    )
  }
  records <- purrr::map(records, nwrs_upload_create_record)
  if (dry_run) {
    return(records)
  }
  response <- nwrs_upload_request(
    "POST",
    "SpeciesUpload/records/batch",
    body = list(records = records),
    api_key = api_key,
    base_url = base_url
  )
  nwrs_upload_json(response)
}

#' Replace one existing NWRSpecies record
#'
#' Use this function only for a record that already exists. To add a new record,
#' use [create_species_record()] instead. This operation is a complete overwrite,
#' not a partial update or merge.
#'
#' @details
#' `record` uses the same named-list payload and case-sensitive field values as
#' [create_species_record()]. Replacement is a full replacement, not a merge:
#' retrieve or construct the complete payload and include every field that
#' should remain on the record. In addition to `refugeCode` and `taxonCode`,
#' replacement requires `status`, `refugeAccepted`, and `isSensitive`.
#' Creation defaults are not added to replacement payloads.
#'
#' @inheritParams create_species_record
#' @return The parsed API response, or the validated payload when
#'   `dry_run = TRUE`.
#' @export
#' @examples
#' \dontrun{
#' replace_species_record(list(
#'   refugeCode = "FF02RNVO00", taxonCode = 93710, status = "Draft",
#'   refugeAccepted = "Undecided", isSensitive = "No"
#' ))
#' }
replace_species_record <- function(
  record,
  api_key = NULL,
  base_url = .nwrs_upload_base_url,
  dry_run = FALSE
) {
  nwrs_upload_check_dry_run(dry_run)
  nwrs_upload_validate_record(record, replace = TRUE)
  if (dry_run) {
    return(record)
  }
  response <- nwrs_upload_request(
    "PUT",
    "SpeciesManage/records",
    body = record,
    api_key = api_key,
    base_url = base_url
  )
  nwrs_upload_json(response)
}

#' Replace multiple existing NWRSpecies records
#'
#' Use this function only for existing records. It does not create missing
#' records; every record must already exist. To add new records, use
#' [create_species_records()] instead.
#'
#' Replacement is a full replacement and the batch is all-or-nothing. All
#' records must already exist, and at most 25 records are allowed.
#'
#' @details
#' Each element of `records` uses the full-replacement payload described in
#' [replace_species_record()]. All records must already exist, and every record
#' is validated locally before the request. The batch is all-or-nothing: a
#' failed record prevents the batch from being applied.
#'
#' @param records List of named record lists. At most 25 records are allowed.
#' @inheritParams create_species_record
#' @return The parsed API response, or the validated payload when
#'   `dry_run = TRUE`.
#' @export
#' @examples
#' \dontrun{
#' replace_species_records(list(
#'   list(refugeCode = "FF02RNVO00", taxonCode = 93710, status = "Draft",
#'        refugeAccepted = "Undecided", isSensitive = "No")
#' ))
#' }
replace_species_records <- function(
  records,
  api_key = NULL,
  base_url = .nwrs_upload_base_url,
  dry_run = FALSE
) {
  nwrs_upload_check_dry_run(dry_run)
  if (
    !is.list(records) ||
      length(records) == 0L ||
      length(records) > .nwrs_upload_replace_batch_limit
  ) {
    nwrs_upload_abort(
      sprintf(
        "`records` must contain between 1 and %s records.",
        .nwrs_upload_replace_batch_limit
      )
    )
  }
  purrr::walk(records, nwrs_upload_validate_record, replace = TRUE)
  if (dry_run) {
    return(records)
  }
  response <- nwrs_upload_request(
    "PUT",
    "SpeciesManage/records/batch",
    body = list(records = records),
    api_key = api_key,
    base_url = base_url
  )
  nwrs_upload_json(response)
}

#' Add URL evidence to an NWRSpecies record
#'
#' `observationDate` must be an ISO date in `YYYY-MM-DD` format.
#' `datePrecisionId` records how precisely that date is known and must be an
#' integer from 1 through 7. The meanings of the IDs are defined by the
#' NWRSpecies API; consult its documentation for the current mapping.
#'
#' @details
#' `evidence` must be a named list using the API's camelCase field names.
#' Supply either `speciesId`, or both `refugeCode` and `taxonCode` to identify
#' the record. The required evidence fields are `url`, `observationDate`,
#' `datePrecisionId`, and at least one logical evidence-type flag set to
#' `TRUE`. `observationDate` must use `YYYY-MM-DD`; `datePrecisionId` must be
#' an integer from 1 through 7. The optional `comments` field stores
#' explanatory text. Use [upload_fields()] to inspect the complete field
#' reference.
#'
#' @param evidence Named list containing an evidence payload. Identify the
#'   record with `speciesId`, or with both `refugeCode` and `taxonCode`.
#'   The optional `comments` field stores explanatory text with the evidence.
#' @inheritParams create_species_record
#' @return The parsed API response, including the `evidenceCode`, or the
#'   validated payload when `dry_run = TRUE`.
#' @export
#' @examples
#' \dontrun{
#' add_species_evidence(list(
#'   speciesId = 481922, url = "https://example.gov/report/123",
#'   observationDate = "2026-05-14", datePrecisionId = 1,
#'   photograph = TRUE, comments = "Photograph supplied with the report."
#' ))
#' }
add_species_evidence <- function(
  evidence,
  api_key = NULL,
  base_url = .nwrs_upload_base_url,
  dry_run = FALSE
) {
  nwrs_upload_check_dry_run(dry_run)
  if (
    !is.list(evidence) ||
      is.null(names(evidence)) ||
      anyNA(names(evidence)) ||
      any(!nzchar(names(evidence)))
  ) {
    nwrs_upload_abort("`evidence` must be a named list.")
  }
  allowed_fields <- .nwrs_upload_evidence_fields$field
  unknown <- setdiff(names(evidence), allowed_fields)
  if (length(unknown) > 0L) {
    nwrs_upload_abort(
      sprintf("Unknown evidence field(s): %s.", paste(unknown, collapse = ", "))
    )
  }
  has_id <- "speciesId" %in% names(evidence)
  has_key <- all(c("refugeCode", "taxonCode") %in% names(evidence))
  if (has_id == has_key) {
    nwrs_upload_abort(
      "Supply either `speciesId` or both `refugeCode` and `taxonCode`."
    )
  }
  if (has_id) {
    nwrs_upload_check_scalar(evidence, "speciesId", "numeric")
    if (evidence$speciesId != floor(evidence$speciesId) || evidence$speciesId <= 0) {
      nwrs_upload_abort("`speciesId` must be a positive integer.")
    }
  } else {
    nwrs_upload_check_scalar(evidence, "refugeCode")
    nwrs_upload_check_scalar(evidence, "taxonCode", "numeric")
    if (evidence$taxonCode != floor(evidence$taxonCode) || evidence$taxonCode <= 0) {
      nwrs_upload_abort("`taxonCode` must be a positive integer.")
    }
  }
  if (
    !"url" %in% names(evidence) ||
      !is.character(evidence$url) ||
      length(evidence$url) != 1L ||
      is.na(evidence$url) ||
      !grepl("^https?://[^ ]+$", evidence$url) ||
      nchar(evidence$url) > 256L
  ) {
    nwrs_upload_abort("`url` must be an http(s) URL of at most 256 characters.")
  }
  if (
    !"observationDate" %in% names(evidence) ||
      !is.character(evidence$observationDate) ||
      length(evidence$observationDate) != 1L ||
      is.na(evidence$observationDate) ||
      !grepl("^\\d{4}-\\d{2}-\\d{2}$", evidence$observationDate) ||
      is.na(tryCatch(
        suppressWarnings(as.Date(evidence$observationDate)),
        error = function(error) as.Date(NA_character_)
      )) ||
      !identical(
        format(tryCatch(
          suppressWarnings(as.Date(evidence$observationDate)),
          error = function(error) as.Date(NA_character_)
        )),
        evidence$observationDate
      )
  ) {
    nwrs_upload_abort("`observationDate` must be a valid ISO date.")
  }
  if (
    !"datePrecisionId" %in% names(evidence) ||
      !is.numeric(evidence$datePrecisionId) ||
      length(evidence$datePrecisionId) != 1L ||
      is.na(evidence$datePrecisionId) ||
      !is.finite(evidence$datePrecisionId) ||
      evidence$datePrecisionId != floor(evidence$datePrecisionId) ||
      !evidence$datePrecisionId %in% 1:7
  ) {
    nwrs_upload_abort("`datePrecisionId` must be an integer from 1 through 7.")
  }
  evidence_fields <- .nwrs_upload_evidence_fields$field[
    .nwrs_upload_evidence_fields$type == "logical"
  ]
  supplied <- intersect(evidence_fields, names(evidence))
  for (field in supplied) {
    if (
      !is.logical(evidence[[field]]) ||
        length(evidence[[field]]) != 1L ||
        is.na(evidence[[field]])
    ) {
      nwrs_upload_abort(sprintf(
        "`%s` must be a single non-missing logical value.",
        field
      ))
    }
  }
  if (
    length(supplied) == 0L ||
      !any(vapply(evidence[supplied], isTRUE, logical(1)))
  ) {
    nwrs_upload_abort("At least one evidence type must be TRUE.")
  }
  if ("comments" %in% names(evidence)) {
    nwrs_upload_check_scalar(evidence, "comments")
  }
  if (dry_run) {
    return(evidence)
  }
  response <- nwrs_upload_request(
    "POST",
    "SpeciesUpload/evidence",
    body = evidence,
    api_key = api_key,
    base_url = base_url
  )
  nwrs_upload_json(response)
}
