# Creating species occurrence records

## Overview

`nwrspeciesr` provides experimental functions for creating NWRSpecies
occurrence records through the authenticated `SpeciesUpload` API. This
tutorial demonstrates a cautious workflow for creating one or more test
records.

By default, write functions target the staging endpoint. If you supply a
`base_url`, verify the target environment before sending a request. The
examples are not evaluated while the package website is built.

## Write operations are not reversible

Confirm the refuge, taxon, payload, permissions, and target environment
before sending a request. Never put an API key directly in a script,
README, or version-controlled file.

## Configure access and check permissions

The upload functions read `NWRSPECIES_API_KEY` when `api_key = NULL`.
Store the key in a user-level `.Renviron` file and restart R before
using it:

``` r

nzchar(Sys.getenv("NWRSPECIES_API_KEY", unset = ""))
```

The default staging endpoint is:

``` text
https://staging-iris.fws.gov/APPS/SpeciesAPI/api/
```

Check which refuge units the key can modify:

``` r

library(nwrspeciesr)

permissions <- get_upload_permissions()
permissions
names(permissions)
```

A successful permissions request identifies writable refuge units; it
does not authorize every species record or every operation. Confirm the
Tetlin row before using its code. The following is illustrative only:

``` r

tetlin_code <- "FF07RTET00"
```

If Tetlin is not listed in `permissions`, stop. Do not guess a refuge
code or copy one from another environment.

## Inspect fields and validate locally

Use
[`upload_fields()`](https://usfws.github.io/nwrspeciesr/reference/upload_fields.md)
to inspect the accepted record fields, types, allowed values, and
creation requirements:

``` r

upload_fields()
```

A creation record requires `refugeCode` and `taxonCode`. Creation fills
in these defaults when they are omitted: `status = "Draft"`,
`refugeAccepted = "Undecided"`, `isSensitive = "No"`, and
`priorityLevel = 3`. `taxonCode` must be an integer ITIS Taxonomic
Serial Number.

Validate a payload without an API key or network request:

``` r

new_record <- list(
  refugeCode = tetlin_code,
  taxonCode = 93710
)

validate_species_record(new_record)
create_species_record(new_record, dry_run = TRUE)
```

The dry run applies the same creation defaults as a real create request.
Enumerated values and tag fields are case-sensitive. See the
[`upload_fields()`](https://usfws.github.io/nwrspeciesr/reference/upload_fields.md)
reference for the complete field list and conditional rules.

## Create one record

After reviewing the dry-run result, send the request to the configured
environment:

``` r

created <- create_species_record(new_record)
created
created$speciesId
```

Save the returned `speciesId` for later evidence operations. Do not use
an ID from another environment.

## Create multiple records

[`create_species_records()`](https://usfws.github.io/nwrspeciesr/reference/create_species_records.md)
accepts up to 50 new records. Records are validated locally before the
request, and the API validates them independently. A successful HTTP
response can therefore contain both successful and failed records;
inspect its `results` element.

``` r

new_records <- list(
  list(refugeCode = tetlin_code, taxonCode = 93710),
  list(refugeCode = tetlin_code, taxonCode = 93711)
)

create_species_records(new_records, dry_run = TRUE)
created_batch <- create_species_records(new_records)
created_batch
```

Use `dry_run = TRUE` to review the defaults and payloads before sending
the batch. Do not use a creation function to edit an existing record.

## If creation returns HTTP 409

A `409 Conflict` means that the refuge/taxon combination already exists
in the target environment. Do not retry the same request unchanged or
assume that it created a duplicate record.

Confirm the refuge code, ITIS taxon code, permissions, and `base_url`.
If the goal is to add evidence, use the known `speciesId` or identify
the record with both `refugeCode` and `taxonCode` in
[`add_species_evidence()`](https://usfws.github.io/nwrspeciesr/reference/add_species_evidence.md).
If the goal is to edit fields, use the replacement workflow only after
constructing the complete intended payload. The package does not
retrieve an existing `speciesId` from a conflict response.

A public query may help locate a visible record, but an empty result
does not prove that an upload record is absent because public results
exclude records such as Draft records.

## Troubleshooting

Upload errors are classed so workflows can distinguish common causes:

| Class | Typical cause |
|----|----|
| `nwrspeciesr_upload_validation_error` | Payload fails local validation |
| `nwrspeciesr_upload_auth_error` | API key is missing or rejected (`401`) |
| `nwrspeciesr_upload_permission_error` | Key lacks permission (`403`) |
| `nwrspeciesr_upload_conflict_error` | Record already exists (`409`) |
| `nwrspeciesr_upload_unprocessable_error` | API rejected the payload (`422`) |
| `nwrspeciesr_upload_api_error` | Other upload HTTP or transport failure |

For HTTP errors, inspect `error$status_code` and `error$response_body`
without printing the API key or authenticated request object.

## Reproducibility

Record the package version, target endpoint, refuge code, taxon code,
and request date for each test. Keep test records identifiable as
staging tests and follow your local process for cleanup or review.
