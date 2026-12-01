# Validate an NWRSpecies record payload

Validates a named list before sending it to an NWRSpecies create or
replace endpoint. No network request is made and the payload is not
modified. Use `replace = TRUE` for a full-replacement payload; this
additionally requires `status`, `refugeAccepted`, and `isSensitive`.

## Usage

``` r
validate_species_record(record, replace = FALSE)
```

## Arguments

- record:

  Named list containing NWRSpecies record fields. Creation payloads
  require `refugeCode` and `taxonCode`.

- replace:

  Logical scalar. If `TRUE`, apply the requirements for a full
  replacement. Defaults to `FALSE`.

## Value

`record` if validation succeeds. Otherwise, an error is raised
describing the first validation problem.

## See also

[`create_species_record()`](https://usfws.github.io/nwrspeciesr/reference/create_species_record.md),
[`replace_species_record()`](https://usfws.github.io/nwrspeciesr/reference/replace_species_record.md),
[`upload_fields()`](https://usfws.github.io/nwrspeciesr/reference/upload_fields.md)

## Examples

``` r
if (FALSE) { # \dontrun{
validate_species_record(list(
  refugeCode = "FF02RNVO00",
  taxonCode = 93710
))

validate_species_record(
  list(
    refugeCode = "FF02RNVO00",
    taxonCode = 93710,
    status = "Draft",
    refugeAccepted = "Undecided",
    isSensitive = "No"
  ),
  replace = TRUE
)
} # }
```
