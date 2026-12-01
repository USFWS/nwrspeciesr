# Download the NWRSpecies species list as a data frame

Queries the CSV-only `SpeciesList/items/DownloadFile` endpoint. Combined
with a large `rows_per_page`, this is the documented way to retrieve all
records in a single call. Accepts the same filters as
[`get_species_list()`](https://usfws.github.io/nwrspeciesr/reference/get_species_list.md).

## Usage

``` r
download_species_list(
  region_number = NULL,
  refuge_code = NULL,
  refuge_name = NULL,
  crosswalk = NULL,
  category_name = NULL,
  occurrence = NULL,
  itis_tsn = NULL,
  sort_by = NULL,
  rows_per_page = NULL,
  page_number = NULL,
  api_version = .nwrs_api_version,
  path = NULL
)
```

## Arguments

- region_number:

  Integer or character scalar. USFWS legacy region (1-8). Passed as
  `RegionNumber`.

- refuge_code:

  Character scalar. Cost center / unit code (e.g. "FF08RANH00"). Passed
  as `RefugeCode`.

- refuge_name:

  Character scalar. Refuge name in any common form (e.g. "Kenai", "kenai
  nwr", "Kenai National Wildlife Refuge"), resolved to a `refuge_code`
  via the
  [refuges](https://usfws.github.io/nwrspeciesr/reference/refuges.md)
  crosswalk. Supply either `refuge_code` or `refuge_name`, not both.

- crosswalk:

  Data frame with `refuge_code` and `refuge_name` columns used to
  resolve `refuge_name`. If `NULL` (default), the bundled
  [refuges](https://usfws.github.io/nwrspeciesr/reference/refuges.md)
  dataset is used. Exact normalized matches are preferred, then
  whole-token partial matches. Ambiguous names error with candidate
  names; unmatched names error with up to three suggestions.

- category_name:

  Character scalar. Taxonomic category (e.g. "Bird"). Validated against
  the documented category set; see
  [`get_species_categories()`](https://usfws.github.io/nwrspeciesr/reference/get_species_categories.md)
  for the live list.

- occurrence:

  Character scalar. One of "NotPresent", "Present", "ProbablyPresent",
  "Unconfirmed". See
  [`get_species_occurrences()`](https://usfws.github.io/nwrspeciesr/reference/get_species_occurrences.md).

- itis_tsn:

  Integer or character scalar. ITIS Taxonomic Serial Number.

- sort_by:

  Character scalar. One of "OrdFamSci", "FamSci", "Sci".

- rows_per_page:

  Integer scalar. Rows per page (API default 100).

- page_number:

  Integer scalar. Page to return (API default 1).

- api_version:

  Character scalar. Required API version.

- path:

  Optional file path. If supplied, the CSV response is written directly
  to this path and the path is returned instead of parsing the file into
  a tibble. The parent directory must exist; an existing file is
  overwritten. The path is returned exactly as supplied. Writing is not
  atomic, so a file-system error can leave a partially written file.

## Value

A tibble parsed from the returned CSV, or `path` when `path` is
supplied. If writing fails, the underlying file-system error is
propagated.

## Examples

``` r
if (FALSE) { # \dontrun{
download_species_list(refuge_code = "FF08RANH00", rows_per_page = 130000)
} # }
```
