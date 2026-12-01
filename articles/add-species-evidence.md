# Adding evidence to species occurrence records

## Overview

[`add_species_evidence()`](https://usfws.github.io/nwrspeciesr/reference/add_species_evidence.md)
adds URL-based evidence to an existing NWRSpecies record through the
authenticated `SpeciesUpload` API. This tutorial explains how to
identify the record, validate the evidence payload, and send it safely.

By default, write functions target the staging endpoint. If you supply a
`base_url`, verify the target environment before sending a request. The
examples are not evaluated while the package website is built.

## Evidence requests modify data

Confirm the record, evidence URL, payload, permissions, and target
environment before sending a request. Never put an API key directly in a
script, README, or version-controlled file.

## Configure access and identify the record

The function reads `NWRSPECIES_API_KEY` when `api_key = NULL`. Store the
key in a user-level `.Renviron` file and restart R before using it:

``` r

nzchar(Sys.getenv("NWRSPECIES_API_KEY", unset = ""))
```

The default staging endpoint is:

``` text
https://staging-iris.fws.gov/APPS/SpeciesAPI/api/
```

Identify the existing record with either its positive `speciesId`, or
with both `refugeCode` and `taxonCode`. Do not supply both
identification methods.

``` r

library(nwrspeciesr)

# Use the speciesId returned by the target environment.
test_species_id <- 481922
```

The ID above is illustrative. Replace it with an ID from the environment
you intend to modify.

## Build and validate an evidence payload

Evidence requires:

- `speciesId`, or both `refugeCode` and `taxonCode`;
- an `http` or `https` URL no longer than 256 characters;
- a valid `observationDate` in `YYYY-MM-DD` format;
- an integer `datePrecisionId` from 1 through 7; and
- at least one evidence-type flag set to `TRUE`.

The meaning of each date precision ID is defined by the NWRSpecies API.
Confirm the current mapping in the API documentation rather than
inferring it from the number.

Use
[`upload_fields()`](https://usfws.github.io/nwrspeciesr/reference/upload_fields.md)
to inspect all evidence fields:

``` r

upload_fields()
```

Validate locally with `dry_run = TRUE`. This does not require an API key
and makes no network request:

``` r

evidence <- list(
  speciesId = test_species_id,
  url = "https://example.gov/report/123",
  observationDate = "2026-05-14",
  datePrecisionId = 1,
  photograph = TRUE,
  comments = "Photograph supplied with the report."
)

add_species_evidence(evidence, dry_run = TRUE)
```

The example URL is a placeholder. Use a stable, publicly accessible
evidence URL appropriate for the record.

## Send the evidence request

After confirming the dry-run payload, send it to the configured
environment:

``` r

evidence_result <- add_species_evidence(evidence)
evidence_result
```

The response includes the evidence identifier returned by the API. Keep
a record of the target endpoint and request time for later review.

## Troubleshooting

For HTTP errors, inspect `error$status_code` and `error$response_body`
without printing the API key or authenticated request object. Common
classes include:

| Class | Typical cause |
|----|----|
| `nwrspeciesr_upload_validation_error` | Evidence fails local validation |
| `nwrspeciesr_upload_auth_error` | API key is missing or rejected (`401`) |
| `nwrspeciesr_upload_permission_error` | Key lacks permission (`403`) |
| `nwrspeciesr_upload_not_found_error` | Endpoint or record was not found (`404`) |
| `nwrspeciesr_upload_unprocessable_error` | API rejected the payload (`422`) |
| `nwrspeciesr_upload_api_error` | Other upload HTTP or transport failure |

If the record cannot be identified, stop rather than guessing an ID or
sending evidence to a different environment.

## Reproducibility

Record the package version, target endpoint, record identifier, evidence
URL, and request date for each test. Keep test evidence identifiable as
staging data when using the staging service, and follow your local
process for cleanup or review.
