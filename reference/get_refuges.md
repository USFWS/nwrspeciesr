# Get the refuge name / unit code crosswalk from the FWS Unit API

Retrieves current national wildlife refuge units from the FWS Unit REST
API via the fwsunitr package and returns a crosswalk suitable for the
`crosswalk` argument of
[`get_species_list()`](https://usfws.github.io/nwrspeciesr/reference/get_species_list.md)
and
[`download_species_list()`](https://usfws.github.io/nwrspeciesr/reference/download_species_list.md),
or as a live alternative to the bundled
[refuges](https://usfws.github.io/nwrspeciesr/reference/refuges.md)
dataset.

## Usage

``` r
get_refuges()
```

## Value

A tibble with columns `refuge_code`, `refuge_name`, and `region_number`.

## Details

Uses the automatically installed fwsunitr package. The returned
`refuge_code` values are the unit (cost center) codes the NWRSpecies API
expects as `RefugeCode`. `region_number` is derived from a Unit API
region code such as `R0007`. The live crosswalk can change independently
of the bundled
[refuges](https://usfws.github.io/nwrspeciesr/reference/refuges.md)
snapshot. Save the returned crosswalk with an analysis if reproducible
name-to-code resolution is important.

## Examples

``` r
if (FALSE) { # \dontrun{
get_refuges()
get_species_list(refuge_name = "Kenai", crosswalk = get_refuges())
} # }
```
