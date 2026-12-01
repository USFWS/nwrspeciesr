# Changelog

## nwrspeciesr 0.3.0

- Add
  [`upload_fields()`](https://usfws.github.io/nwrspeciesr/reference/upload_fields.md)
  to document upload and evidence fields, allowed values, and
  requirements.
- Add
  [`validate_species_record()`](https://usfws.github.io/nwrspeciesr/reference/validate_species_record.md)
  for validating create and full-replacement payloads without an API
  request.
- Expand authenticated upload and edit workflows with single-record and
  batch create and replace operations, evidence comments, and improved
  API error details.
- Add `dry_run = TRUE` support to authenticated write functions and
  include request metadata on successful API responses.
- Improve validation for missing numeric values, invalid dates, unknown
  evidence fields, and API-version-specific lookup values.
- Add structured error classes, refuge crosswalk validation, and clearer
  refuge-name matching behavior.
- Add package checks for Ubuntu and Windows through GitHub Actions and
  expand test coverage and user documentation.

## nwrspeciesr 0.2.0

- Add `nwrspeciesr_request` metadata attributes to successful API
  responses for reproducibility.

- Add `dry_run = TRUE` support to authenticated write functions so
  payloads can be validated and inspected without an API key or network
  request.

- Add
  [`validate_species_record()`](https://usfws.github.io/nwrspeciesr/reference/validate_species_record.md)
  for validating create and full-replacement payloads without making an
  API request.

- Derive evidence validation and
  [`upload_fields()`](https://usfws.github.io/nwrspeciesr/reference/upload_fields.md)
  documentation from one shared field definition.

- Use typed tibble row binding in
  [`upload_fields()`](https://usfws.github.io/nwrspeciesr/reference/upload_fields.md)
  rather than base [`rbind()`](https://rdrr.io/r/base/cbind.html).

- Add package checks for Ubuntu and Windows through GitHub Actions,
  validate the live refuge crosswalk schema, and clarify download and
  refuge-name matching behavior.

- Clarify the HTTP 409 conflict workflow after an attempted record
  creation.

- Document structured error classes and upload error fields in the
  package help, README, and upload guide.

- Add
  [`upload_fields()`](https://usfws.github.io/nwrspeciesr/reference/upload_fields.md)
  as a reference for upload and evidence fields, allowed values, and
  requirements.

- Standardize `api_version` validation across lookup functions and
  improve upload validation messages. Upload API errors now include the
  server-provided detail when available.

- Align upload and edit operations with the NWRSpecies API V3
  specification: use `SpeciesManage` for replacements, limit create
  batches to 50 records, and support evidence comments.

- Fix package metadata and update README documentation for the
  experimental authenticated upload API.

- Harden upload record and evidence validation for missing numeric
  values, invalid dates, and unknown evidence fields.

- Add experimental authenticated upload and edit functions for the
  internal `SpeciesUpload` API, including permissions, single-record and
  batch create and replace operations, and evidence URLs.

- [`get_species_categories()`](https://usfws.github.io/nwrspeciesr/reference/get_species_categories.md)
  and
  [`get_species_occurrences()`](https://usfws.github.io/nwrspeciesr/reference/get_species_occurrences.md)
  document their API-version-specific lookup values.

- [`get_species_list()`](https://usfws.github.io/nwrspeciesr/reference/get_species_list.md)
  now reports mutual `refuge_code`/`refuge_name` errors with a
  package-specific class.

- Add file-backed downloads through the `path` argument of
  [`download_species_list()`](https://usfws.github.io/nwrspeciesr/reference/download_species_list.md).

- Add structured API and response-schema errors for programmatic error
  handling.

- Improve validation, refuge-name matching, API timeouts, and retry
  handling.

- Add automated R CMD check coverage for release and development R on
  Linux and Windows.

- Add test coverage reporting and a reproducible README source document.

## nwrspeciesr 0.1.0

Initial release. Provides a read-only R interface to the U.S. Fish &
Wildlife Service NWRSpecies (formerly FWSpecies) occurrence database.

### Features

- [`get_species_list()`](https://usfws.github.io/nwrspeciesr/reference/get_species_list.md)
  retrieves refuge species occurrence records from the public
  `SpeciesList/items` endpoint, with optional filters for region,
  refuge, taxonomic category, occurrence, and ITIS TSN, plus sorting and
  pagination.
- [`download_species_list()`](https://usfws.github.io/nwrspeciesr/reference/download_species_list.md)
  retrieves records from the CSV `DownloadFile` endpoint.
- [`get_species_categories()`](https://usfws.github.io/nwrspeciesr/reference/get_species_categories.md)
  and
  [`get_species_occurrences()`](https://usfws.github.io/nwrspeciesr/reference/get_species_occurrences.md)
  return the valid category and occurrence values accepted by the API.
- [`get_refuges()`](https://usfws.github.io/nwrspeciesr/reference/get_refuges.md)
  retrieves a live refuge name / unit code crosswalk from the FWS Unit
  REST API via the **fwsunitr** package.
