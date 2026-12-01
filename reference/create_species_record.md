# Create one NWRSpecies record

Use this function only when the refuge/taxon record does not already
exist. To edit an existing record, use
[`replace_species_record()`](https://usfws.github.io/nwrspeciesr/reference/replace_species_record.md)
instead. A create request for an existing record may return HTTP 409.

## Usage

``` r
create_species_record(
  record,
  api_key = NULL,
  base_url = .nwrs_upload_base_url,
  dry_run = FALSE
)
```

## Arguments

- record:

  Named list containing API field names. `refugeCode` and `taxonCode`
  are required; omitted creation fields receive documented API defaults.

- api_key:

  Character scalar. API key, or `NULL` to read `NWRSPECIES_API_KEY`.

- base_url:

  Character scalar. Upload API base URL.

- dry_run:

  Logical scalar. If `TRUE`, validate and return the payload without
  requiring an API key or making a request.

## Value

The parsed API response, including the created `speciesId`, or the
validated payload when `dry_run = TRUE`.

## Details

If creation returns HTTP 409, the refuge/taxon combination already
exists in the target environment. Do not retry creation unchanged.
Confirm the refuge, taxon, permissions, and `base_url`, then use
[`add_species_evidence()`](https://usfws.github.io/nwrspeciesr/reference/add_species_evidence.md)
for evidence or
[`replace_species_record()`](https://usfws.github.io/nwrspeciesr/reference/replace_species_record.md)
only with a complete replacement payload. The package does not
automatically retrieve an existing `speciesId` from a conflict response.
If the record cannot be identified or its complete payload cannot be
reconstructed, resolve the conflict through the API owner or
administrative workflow rather than sending a guessed replacement.

`record` must be a named list using the API's camelCase field names. The
required fields are `refugeCode` and `taxonCode`; `taxonCode` must be an
integer ITIS Taxonomic Serial Number. Omitted creation fields receive
these defaults: `status = "Draft"`, `refugeAccepted = "Undecided"`,
`isSensitive = "No"`, and `priorityLevel = 3`.

Values for enumerated fields and tag fields are case-sensitive and must
use the spellings listed by
[`upload_fields()`](https://usfws.github.io/nwrspeciesr/reference/upload_fields.md).
Tag fields are supplied as a comma-separated character string. Some
fields are conditional: abundance is valid only for `Present` or
`Present-Adjacent` occurrence, and all four seasonal abundance fields
must be supplied together or omitted together. Use
[`upload_fields()`](https://usfws.github.io/nwrspeciesr/reference/upload_fields.md)
to inspect the complete field reference.

## Examples

``` r
if (FALSE) { # \dontrun{
create_species_record(list(refugeCode = "FF02RNVO00", taxonCode = 93710))
} # }
```
