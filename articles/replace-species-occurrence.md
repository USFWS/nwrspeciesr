# Replacing existing species occurrence records

## Overview

[`replace_species_record()`](https://usfws.github.io/nwrspeciesr/reference/replace_species_record.md)
and
[`replace_species_records()`](https://usfws.github.io/nwrspeciesr/reference/replace_species_records.md)
perform complete replacements of existing NWRSpecies records. They are
not partial updates or merges. This tutorial focuses on constructing and
validating replacement payloads safely.

By default, write functions target the production endpoint. If you
supply a `base_url`, verify the target environment before sending a
request. The examples in this tutorial intentionally stop at local
validation; no replacement request is sent.

## Replacement can remove omitted fields

Before replacing a record, obtain or construct the complete intended
payload. Include every field that should remain, including `status`,
`refugeAccepted`, and `isSensitive`. Never send a list containing only
the field you want to change.

## Configure access and check permissions

The upload functions read `NWRSPECIES_API_KEY` when `api_key = NULL`.
Store the key in a user-level `.Renviron` file and restart R before
using it. A key is not needed for the validation examples below.

``` r

nzchar(Sys.getenv("NWRSPECIES_API_KEY", unset = ""))
```

The default production endpoint is:

``` text
https://iris.fws.gov/APPS/SpeciesAPI/api/
```

Before a real replacement, check which refuge units the key can modify:

``` r

library(nwrspeciesr)

permissions <- get_upload_permissions()
permissions
```

A successful permissions request identifies writable refuge units; it
does not authorize every record or operation. Confirm the target refuge
in the response rather than guessing a code. The following is
illustrative only:

``` r

tetlin_code <- "FF07RTET00"
```

## Understand replacement requirements

Use
[`upload_fields()`](https://usfws.github.io/nwrspeciesr/reference/upload_fields.md)
to inspect the complete record schema:

``` r

upload_fields()
```

Every replacement requires:

- `refugeCode` and `taxonCode`;
- `status`, `refugeAccepted`, and `isSensitive`; and
- every other field that should remain on the record.

Creation defaults are **not** added to replacement payloads. Values and
tag strings are case-sensitive, and conditional fields must follow the
rules in the
[`upload_fields()`](https://usfws.github.io/nwrspeciesr/reference/upload_fields.md)
reference.

## Validate one replacement

The following is an example payload for local validation only. It is not
a complete production record and must not be sent as-is unless the
omitted fields are intentionally absent.

``` r

replacement <- list(
  refugeCode = tetlin_code,
  taxonCode = 93710,
  status = "Draft",
  refugeAccepted = "Undecided",
  isSensitive = "No",
  occurrence = "Present",
  occurrenceNote = "Test record for production workflow"
)

validate_species_record(replacement, replace = TRUE)
replace_species_record(replacement, dry_run = TRUE)
```

Both calls make no network request.
[`validate_species_record()`](https://usfws.github.io/nwrspeciesr/reference/validate_species_record.md)
returns the original payload when it is valid; the replacement dry run
returns the same validated payload without applying creation defaults.

For a real replacement, first expand `replacement` to the complete
intended record and review the dry-run result. Only then would a
workflow send
[`replace_species_record()`](https://usfws.github.io/nwrspeciesr/reference/replace_species_record.md)
with the appropriate `api_key` and `base_url`.

## Validate a replacement batch

[`replace_species_records()`](https://usfws.github.io/nwrspeciesr/reference/replace_species_records.md)
accepts at most 25 existing records and is all-or-nothing: if one record
fails, the batch is not applied. Validate every record before submitting
it.

``` r

batch_replacements <- list(
  list(
    refugeCode = tetlin_code,
    taxonCode = 93710,
    status = "Draft",
    refugeAccepted = "Undecided",
    isSensitive = "No",
    occurrence = "Present"
  ),
  list(
    refugeCode = tetlin_code,
    taxonCode = 93711,
    status = "Draft",
    refugeAccepted = "Undecided",
    isSensitive = "No",
    occurrence = "Probably Present"
  )
)

purrr::walk(
  batch_replacements,
  validate_species_record,
  replace = TRUE
)
replace_species_records(batch_replacements, dry_run = TRUE)
```

The examples above validate locally only. For a real batch, preserve the
complete intended payload for every existing record before considering a
write request.

## Conflicts and troubleshooting

Replacement is for records that already exist. If a create request
returns HTTP 409, do not retry creation unchanged. Confirm the refuge,
taxon, permissions, and target environment before deciding whether you
can construct a complete replacement payload.

A public query may help locate a visible record, but an empty result
does not prove that an upload record is absent because public results
exclude records such as Draft records. The package does not provide a
general read-before- replace operation for internal upload records.

For HTTP errors, inspect `error$status_code` and `error$response_body`
without printing the API key or authenticated request object. The main
error classes include:

| Class | Typical cause |
|----|----|
| `nwrspeciesr_upload_validation_error` | Payload fails local validation |
| `nwrspeciesr_upload_auth_error` | API key is missing or rejected (`401`) |
| `nwrspeciesr_upload_permission_error` | Key lacks permission (`403`) |
| `nwrspeciesr_upload_not_found_error` | Endpoint or record was not found (`404`) |
| `nwrspeciesr_upload_unprocessable_error` | API rejected the payload (`422`) |
| `nwrspeciesr_upload_api_error` | Other upload HTTP or transport failure |

## Reproducibility

Record the package version, target endpoint, refuge code, taxon code,
and request date for each validation or test. Keep test records
identifiable as test records and follow your local process for cleanup
or review.
