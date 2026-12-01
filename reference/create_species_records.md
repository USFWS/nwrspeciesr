# Create multiple NWRSpecies records

Use this function only for new records. It does not edit existing
records; an existing refuge/taxon combination may produce an individual
conflict in the batch response. Use
[`replace_species_records()`](https://usfws.github.io/nwrspeciesr/reference/replace_species_records.md)
to edit existing records.

## Usage

``` r
create_species_records(
  records,
  api_key = NULL,
  base_url = .nwrs_upload_base_url,
  dry_run = FALSE
)
```

## Arguments

- records:

  List of named record lists. At most 50 records are allowed. The API
  validates records independently, so a successful response can contain
  both created and failed records.

- api_key:

  Character scalar. API key, or `NULL` to read `NWRSPECIES_API_KEY`.

- base_url:

  Character scalar. Upload API base URL.

- dry_run:

  Logical scalar. If `TRUE`, validate and return the payload without
  requiring an API key or making a request.

## Value

The parsed batch response. Individual failures are returned in its
`results` element; a successful HTTP response can contain failed
records.

## Details

Each element of `records` uses the same named-list payload as
[`create_species_record()`](https://usfws.github.io/nwrspeciesr/reference/create_species_record.md).
Records are validated locally before the batch request. The API
validates records independently, so a successful HTTP response can
contain both created and failed records; inspect the returned `results`
element for per-record outcomes.

## Examples

``` r
if (FALSE) { # \dontrun{
create_species_records(list(
  list(refugeCode = "FF02RNVO00", taxonCode = 93710),
  list(refugeCode = "FF02RNVO00", taxonCode = 93711)
))
} # }
```
