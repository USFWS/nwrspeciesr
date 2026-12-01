# Replace one existing NWRSpecies record

Use this function only for a record that already exists. To add a new
record, use
[`create_species_record()`](https://usfws.github.io/nwrspeciesr/reference/create_species_record.md)
instead. This operation is a complete overwrite, not a partial update or
merge.

## Usage

``` r
replace_species_record(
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

The parsed API response, or the validated payload when `dry_run = TRUE`.

## Details

`record` uses the same named-list payload and case-sensitive field
values as
[`create_species_record()`](https://usfws.github.io/nwrspeciesr/reference/create_species_record.md).
Replacement is a full replacement, not a merge: retrieve or construct
the complete payload and include every field that should remain on the
record. In addition to `refugeCode` and `taxonCode`, replacement
requires `status`, `refugeAccepted`, and `isSensitive`. Creation
defaults are not added to replacement payloads.

## Examples

``` r
if (FALSE) { # \dontrun{
replace_species_record(list(
  refugeCode = "FF02RNVO00", taxonCode = 93710, status = "Draft",
  refugeAccepted = "Undecided", isSensitive = "No"
))
} # }
```
