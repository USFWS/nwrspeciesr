# Replace multiple existing NWRSpecies records

Use this function only for existing records. It does not create missing
records; every record must already exist. To add new records, use
[`create_species_records()`](https://usfws.github.io/nwrspeciesr/reference/create_species_records.md)
instead.

## Usage

``` r
replace_species_records(
  records,
  api_key = NULL,
  base_url = .nwrs_upload_base_url,
  dry_run = FALSE
)
```

## Arguments

- records:

  List of named record lists. At most 25 records are allowed.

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

Replacement is a full replacement and the batch is all-or-nothing. All
records must already exist, and at most 25 records are allowed.

Each element of `records` uses the full-replacement payload described in
[`replace_species_record()`](https://usfws.github.io/nwrspeciesr/reference/replace_species_record.md).
All records must already exist, and every record is validated locally
before the request. The batch is all-or-nothing: a failed record
prevents the batch from being applied.

## Examples

``` r
if (FALSE) { # \dontrun{
replace_species_records(list(
  list(refugeCode = "FF02RNVO00", taxonCode = 93710, status = "Draft",
       refugeAccepted = "Undecided", isSensitive = "No")
))
} # }
```
