# Add URL evidence to an NWRSpecies record

`observationDate` must be an ISO date in `YYYY-MM-DD` format.
`datePrecisionId` records how precisely that date is known and must be
an integer from 1 through 7. The meanings of the IDs are defined by the
NWRSpecies API; consult its documentation for the current mapping.

## Usage

``` r
add_species_evidence(
  evidence,
  api_key = NULL,
  base_url = .nwrs_upload_base_url,
  dry_run = FALSE
)
```

## Arguments

- evidence:

  Named list containing an evidence payload. Identify the record with
  `speciesId`, or with both `refugeCode` and `taxonCode`. The optional
  `comments` field stores explanatory text with the evidence.

- api_key:

  Character scalar. API key, or `NULL` to read `NWRSPECIES_API_KEY`.

- base_url:

  Character scalar. Upload API base URL.

- dry_run:

  Logical scalar. If `TRUE`, validate and return the payload without
  requiring an API key or making a request.

## Value

The parsed API response, including the `evidenceCode`, or the validated
payload when `dry_run = TRUE`.

## Details

`evidence` must be a named list using the API's camelCase field names.
Supply either `speciesId`, or both `refugeCode` and `taxonCode` to
identify the record. The required evidence fields are `url`,
`observationDate`, `datePrecisionId`, and at least one logical
evidence-type flag set to `TRUE`. `observationDate` must use
`YYYY-MM-DD`; `datePrecisionId` must be an integer from 1 through 7. The
optional `comments` field stores explanatory text. Use
[`upload_fields()`](https://usfws.github.io/nwrspeciesr/reference/upload_fields.md)
to inspect the complete field reference.

## Examples

``` r
if (FALSE) { # \dontrun{
add_species_evidence(list(
  speciesId = 481922, url = "https://example.gov/report/123",
  observationDate = "2026-05-14", datePrecisionId = 1,
  photograph = TRUE, comments = "Photograph supplied with the report."
))
} # }
```
