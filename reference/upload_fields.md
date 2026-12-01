# List NWRSpecies upload fields and allowed values

Returns a reference table for the named lists accepted by the upload and
replacement functions. The table documents record fields and evidence
fields, including required fields, expected types, allowed values, and
constraints.

## Usage

``` r
upload_fields()
```

## Value

A tibble with columns `scope`, `field`, `required_create`,
`required_replace`, `type`, `allowed_values`, and `notes`.

## Details

The `required_create` and `required_replace` columns describe record
payloads. Evidence requirements are conditional: `speciesId`, or both
`refugeCode` and `taxonCode`, identify the target record, while `url`,
`observationDate`, `datePrecisionId`, and at least one evidence-type
flag are required by
[`add_species_evidence()`](https://usfws.github.io/nwrspeciesr/reference/add_species_evidence.md).

## Examples

``` r
if (FALSE) { # \dontrun{
upload_fields()
upload_fields()[upload_fields()$scope == "record", ]
} # }
```
