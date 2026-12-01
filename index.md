# nwrspeciesr

## Overview

**nwrspeciesr** is an R interface to the U.S. Fish and Wildlife Service
National Wildlife Refuge System species occurrence database (NWRSpecies,
formerly FWSpecies). It supports retrieval of refuge species data and
experimental authenticated upload operations.

## Installation

``` r

pak::pak("USFWS/nwrspeciesr")
```

The `fwsunitr` dependency is installed automatically.

## Usage

### Choose the right function

| Goal | Function |
|:---|:---|
| Retrieve one page of species occurrence records | [`get_species_list()`](https://usfws.github.io/nwrspeciesr/reference/get_species_list.md) |
| Download a larger CSV extract | [`download_species_list()`](https://usfws.github.io/nwrspeciesr/reference/download_species_list.md) |
| Look up valid taxonomic categories | [`get_species_categories()`](https://usfws.github.io/nwrspeciesr/reference/get_species_categories.md) |
| Look up valid occurrence values | [`get_species_occurrences()`](https://usfws.github.io/nwrspeciesr/reference/get_species_occurrences.md) |
| Resolve current refuge names and codes | [`get_refuges()`](https://usfws.github.io/nwrspeciesr/reference/get_refuges.md) |
| Inspect upload fields and allowed values | [`upload_fields()`](https://usfws.github.io/nwrspeciesr/reference/upload_fields.md) |
| Validate a record payload without sending it | [`validate_species_record()`](https://usfws.github.io/nwrspeciesr/reference/validate_species_record.md) |
| Check which refuges an API key can modify | [`get_upload_permissions()`](https://usfws.github.io/nwrspeciesr/reference/get_upload_permissions.md) |
| Create one new record | [`create_species_record()`](https://usfws.github.io/nwrspeciesr/reference/create_species_record.md) |
| Create multiple new records | [`create_species_records()`](https://usfws.github.io/nwrspeciesr/reference/create_species_records.md) |
| Fully replace one existing record | [`replace_species_record()`](https://usfws.github.io/nwrspeciesr/reference/replace_species_record.md) |
| Fully replace multiple existing records | [`replace_species_records()`](https://usfws.github.io/nwrspeciesr/reference/replace_species_records.md) |
| Add URL evidence to a record | [`add_species_evidence()`](https://usfws.github.io/nwrspeciesr/reference/add_species_evidence.md) |

The upload and replacement functions are experimental, require
authentication, and can modify NWRSpecies data. Review the upload guide
before using them.

### Minimal read-only quickstart

Retrieve bird records marked as present at Kodiak National Wildlife
Refuge:

``` r

library(nwrspeciesr)

kodiak_birds <- get_species_list(
  refuge_name = "Kodiak",
  category_name = "Bird",
  occurrence = "Present"
)

nrow(kodiak_birds)
names(kodiak_birds)
```

[`get_species_list()`](https://usfws.github.io/nwrspeciesr/reference/get_species_list.md)
returns one page of records as a tibble. Returned fields vary with the
API response, but commonly include:

| Field group | Representative columns | Description |
|:---|:---|:---|
| Record identifiers | `SpeciesID`, `ITIS_TSN` | NWRSpecies record and taxon identifiers |
| Taxonomy | `ScientificName`, `CommonName`, `CategoryName` | Scientific name, common name, and broad taxonomic group |
| Occurrence | `Occurrence` | Occurrence status for the refuge |
| Refuge | `RefugeCode`, `RefugeName`, `RegionNumber` | Refuge unit and USFWS region |
| Notes and metadata | API-specific fields | Additional notes or source metadata |

These are representative fields rather than a guaranteed schema. Use
`names(kodiak_birds)` or `glimpse(kodiak_birds)` to inspect the current
response before referring to a column in an analysis. Use
[`download_species_list()`](https://usfws.github.io/nwrspeciesr/reference/download_species_list.md)
when you need a larger extract, and inspect the returned column names
because the API response schema may change.

### Understanding pagination

[`get_species_list()`](https://usfws.github.io/nwrspeciesr/reference/get_species_list.md)
uses the API’s paged endpoint. Set `rows_per_page` to control the number
of records requested per page and `page_number` to select which page to
retrieve. For example, these calls request two separate pages with 100
records each:

``` r

page_1 <- get_species_list(
  refuge_name = "Kodiak",
  rows_per_page = 100,
  page_number = 1
)

page_2 <- get_species_list(
  refuge_name = "Kodiak",
  rows_per_page = 100,
  page_number = 2
)
```

The API may impose a maximum page size, so check the number of returned
rows with [`nrow()`](https://rdrr.io/r/base/nrow.html) rather than
assuming that every requested row was returned. Use
[`download_species_list()`](https://usfws.github.io/nwrspeciesr/reference/download_species_list.md)
for a larger extract when you do not need to manage pages yourself. For
very large responses, supply its `path` argument to write the CSV
directly to a file.

### Getting refuge species data

Use
[`get_species_list()`](https://usfws.github.io/nwrspeciesr/reference/get_species_list.md)
to retrieve species occurrence records with optional filters for region,
refuge, taxonomic category, occurrence, and ITIS TSN. Use
[`download_species_list()`](https://usfws.github.io/nwrspeciesr/reference/download_species_list.md)
to retrieve the CSV download endpoint, including large responses saved
directly to a file. The lookup functions return valid category and
occurrence values.

``` r

library(nwrspeciesr)

get_species_list(
  region_number = 7,
  category_name = "Bird",
  occurrence = "Present"
)

get_species_list(refuge_code = "FF07RKDK00")
get_species_categories()
get_species_occurrences()

download_species_list(
  refuge_code = "FF07RKDK00",
  rows_per_page = 130000,
  path = "species-list.csv"
)
```

Refuges can also be selected by name. Matching is case-insensitive and
tolerant of common variants such as “Kenai”, “kenai nwr”, and “Kenai
National Wildlife Refuge”:

``` r

get_species_list(refuge_name = "kenai nwr")
```

By default,
[`get_species_list()`](https://usfws.github.io/nwrspeciesr/reference/get_species_list.md)
uses a copy of the refuge name-to-code crosswalk included with the
package. Choose between the bundled and live crosswalks based on your
reproducibility needs:

| Crosswalk | Advantage | Limitation |
|:---|:---|:---|
| Bundled `refuges` dataset | Reproducible and available without a network request | May not include recent refuge name or code changes |
| [`get_refuges()`](https://usfws.github.io/nwrspeciesr/reference/get_refuges.md) result | Uses the current FWS Unit API names and codes | Requires network access and may change over time |

To retrieve the current crosswalk from the FWS Unit API, run
[`get_refuges()`](https://usfws.github.io/nwrspeciesr/reference/get_refuges.md)
and pass the result to `crosswalk`.

``` r

current_refuges <- get_refuges()
get_species_list(refuge_name = "Kenai", crosswalk = current_refuges)
```

Only the public `SpeciesListBasic` method is exposed by the public API.
Sensitive species and records with a Draft status are never returned.
Ambiguous refuge names return an informative error listing the
candidates.

### Uploading refuge species data

Uploading is an experimental, authenticated workflow. Configure the API
environment and verify permissions first, then validate the payload with
a dry run before sending a create, replace, or evidence request.

#### Configure access

Store the API key in the `NWRSPECIES_API_KEY` environment variable
rather than committing it to a script or repository. For persistent
local use, open your user-level `.Renviron` file with
`usethis::edit_r_environ()` and add:

``` text
NWRSPECIES_API_KEY=your-api-key
```

Restart R after saving the file. Do not include `.Renviron` in version
control or share the key. To verify that R can see the key without
printing it, use:

``` r

nzchar(Sys.getenv("NWRSPECIES_API_KEY"))
```

For one-off use, you can pass a key explicitly with `api_key`.

The upload API defaults to the staging server at
`https://staging-iris.fws.gov/APPS/SpeciesAPI/api/` while the service is
under testing. Use the `base_url` argument to select another
environment, and confirm the target before sending a write request.
Check which refuges the key can modify with
[`get_upload_permissions()`](https://usfws.github.io/nwrspeciesr/reference/get_upload_permissions.md).

#### Choose an operation

| Operation | Use when | Important behavior |
|:---|:---|:---|
| [`create_species_record()`](https://usfws.github.io/nwrspeciesr/reference/create_species_record.md) | You are adding one new record | Requires `refugeCode` and `taxonCode`; applies creation defaults; may return HTTP 409 if the record already exists |
| [`create_species_records()`](https://usfws.github.io/nwrspeciesr/reference/create_species_records.md) | You are adding multiple new records | Accepts up to 50 records; individual records can succeed or fail in one successful response |
| [`replace_species_record()`](https://usfws.github.io/nwrspeciesr/reference/replace_species_record.md) | You are editing one existing record | Requires the complete intended record; does not apply creation defaults |
| [`replace_species_records()`](https://usfws.github.io/nwrspeciesr/reference/replace_species_records.md) | You are editing multiple existing records | Accepts up to 25 records and has all-or-nothing batch behavior |
| [`add_species_evidence()`](https://usfws.github.io/nwrspeciesr/reference/add_species_evidence.md) | You are adding URL evidence | Adds evidence to an existing record |

> **Create versus replace:** Use `create_*()` only for a new record and
> `replace_*()` only for an existing record. Replacement is a complete
> overwrite, not a partial update or merge.

#### Validate before sending

Use
[`validate_species_record()`](https://usfws.github.io/nwrspeciesr/reference/validate_species_record.md)
or `dry_run = TRUE` to inspect a payload without requiring an API key or
making a network request. Creation dry runs include the same defaults as
a real create request; replacement and evidence dry runs return the
validated payload unchanged:

``` r

create_species_record(
  list(refugeCode = "FF02RNVO00", taxonCode = 93710),
  dry_run = TRUE
)
```

These functions can modify NWRSpecies data, so verify the permissions
and payload before sending a request. Include every field that should
remain when replacing a record, including `status`, `refugeAccepted`,
and `isSensitive`.

#### Send a request

The following end-to-end example sends real requests to the configured
environment. Use the staging environment and verify the payload before
running it:

``` r

permissions <- get_upload_permissions()

created <- create_species_record(
  list(
    refugeCode = permissions$refugeCode[[1]],
    taxonCode = 93710
  )
)

add_species_evidence(list(
  speciesId = created$speciesId,
  url = "https://example.gov/report/123",
  observationDate = "2026-05-14",
  datePrecisionId = 1,
  photograph = TRUE
))
```

For batch limits and complete field-validation rules, see the function
documentation and the [upload and edit
guide](https://usfws.github.io/nwrspeciesr/vignettes/upload-edit-species-occurrence.Rmd).

#### When creation returns HTTP 409

A `409 Conflict` means the refuge/taxon combination already exists in
the target environment. Do not retry the same create request. Use
[`add_species_evidence()`](https://usfws.github.io/nwrspeciesr/reference/add_species_evidence.md)
for an existing record, or use
[`replace_species_record()`](https://usfws.github.io/nwrspeciesr/reference/replace_species_record.md)
only when you can construct the complete replacement payload. If you
cannot identify or reconstruct the record, stop and resolve the conflict
through the API owner or administrative workflow. Inspect
`error$response_body` for server details when troubleshooting.

#### Evidence dates and precision

`observationDate` must be a valid date in `YYYY-MM-DD` format. The
separate `datePrecisionId` value, an integer from 1 through 7, records
how precisely the observation date is known. Its meaning is defined by
the NWRSpecies API; do not assume that `1` represents a particular
precision level. Confirm the current mapping in the [NWRSpecies API
documentation](https://iris.fws.gov/APPS/SpeciesAPI/swagger/index.html)
for the environment you are using. The value `1` in the example is
illustrative only.

### Request metadata

Successful network responses include an `nwrspeciesr_request` attribute.
It is a list containing the HTTP method, final URL, endpoint path, query
parameters, base URL, status code, UTC retrieval time, and package
version. API keys are not included. The attribute is available on
returned tibbles, upload response objects, and file paths returned by
[`download_species_list()`](https://usfws.github.io/nwrspeciesr/reference/download_species_list.md):

``` r

records <- get_species_list(refuge_name = "Kodiak")
attr(records, "nwrspeciesr_request")
```

Dry-run results do not have this attribute because no network request is
made.

## Getting help

Contact the [project maintainer](mailto:mccrea_cobb@fws.gov) or submit a
[GitHub Issue](https://github.com/USFWS/nwrspeciesr/issues).

## Contribute

Issues and pull requests are welcome. Please include a minimal
reproducible example when reporting a problem.

## AI assistance disclaimer

This package was developed with assistance from generative AI tools.
AI-assisted content was reviewed, tested, and edited by the package
maintainer, who is responsible for the final software.

------------------------------------------------------------------------

![Creative Commons Zero Universal v1.0
License](https://i.creativecommons.org/l/zero/1.0/88x31.png) This work
is licensed under a [Creative Commons Zero Universal v1.0
License](https://creativecommons.org/publicdomain/zero/1.0/).
