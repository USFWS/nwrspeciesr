#' List NWRSpecies upload fields and allowed values
#'
#' Returns a reference table for the named lists accepted by the upload and
#' replacement functions. The table documents record fields and evidence fields,
#' including required fields, expected types, allowed values, and constraints.
#'
#' The `required_create` and `required_replace` columns describe record
#' payloads. Evidence requirements are conditional: `speciesId`, or both
#' `refugeCode` and `taxonCode`, identify the target record, while `url`,
#' `observationDate`, `datePrecisionId`, and at least one evidence-type flag
#' are required by [add_species_evidence()].
#'
#' @return A tibble with columns `scope`, `field`, `required_create`,
#'   `required_replace`, `type`, `allowed_values`, and `notes`.
#' @export
#' @examples
#' \dontrun{
#' upload_fields()
#' upload_fields()[upload_fields()$scope == "record", ]
#' }
upload_fields <- function() {
  record_fields <- .nwrs_upload_fields
  record_allowed <- rep("", length(record_fields))
  record_allowed[5L] <- paste(.nwrs_upload_occurrences, collapse = ", ")
  record_allowed[7L] <- paste(.nwrs_upload_occurrence_tags, collapse = ", ")
  record_allowed[8L] <- paste(.nwrs_upload_origins, collapse = ", ")
  record_allowed[10L] <- paste(.nwrs_upload_origin_tags, collapse = ", ")
  record_allowed[11L] <- paste(.nwrs_upload_abundance, collapse = ", ")
  record_allowed[13:16] <- paste(.nwrs_upload_seasonal_abundance, collapse = ", ")
  record_allowed[21L] <- paste(.nwrs_upload_status, collapse = ", ")
  record_allowed[22L] <- paste(.nwrs_upload_refuge_accepted, collapse = ", ")
  record_allowed[23L] <- paste(.nwrs_upload_sensitive, collapse = ", ")
  record_allowed[29L] <- "1 or 3"

  record_notes <- rep("", length(record_fields))
  record_notes[c(1, 2, 5, 8, 11, 13:16, 21:23, 29)] <- c(
    "Writable refuge unit code.",
    "ITIS Taxonomic Serial Number; must be an integer.",
    "Occurrence determines whether abundance fields are valid.",
    "Origin determines which origin tags may apply.",
    "Only valid for Present or Present-Adjacent occurrence.",
    rep("Supply all four seasonal abundance fields or none.", 4L),
    "Draft is the creation default.",
    "Undecided is the creation default.",
    "No is the creation default.",
    "Creation default is 3."
  )

  record <- tibble::tibble(
    scope = "record",
    field = record_fields,
    required_create = c("yes", "yes", rep("no", 27L)),
    required_replace = c(
      rep("no", 20L), "yes", "yes", "yes", rep("no", 6L)
    ),
    type = c("character", "numeric", rep("character", 26L), "numeric"),
    allowed_values = record_allowed,
    notes = record_notes
  )

  evidence <- .nwrs_upload_evidence_fields
  evidence$scope <- "evidence"
  evidence$required_create <- "no"
  evidence$required_replace <- "no"
  evidence <- evidence[, c(
    "scope", "field", "required_create", "required_replace",
    "type", "allowed_values", "notes"
  )]

  vctrs::vec_rbind(record, evidence)
}
