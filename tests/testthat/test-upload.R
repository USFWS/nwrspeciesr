test_that("upload permissions uses the API key header", {
  captured <- NULL
  httr2::local_mocked_responses(function(req) {
    captured <<- req
    mock_json('[{"refugeCode":"FF02RNVO00"}]')
  })
  result <- get_upload_permissions(api_key = "test-key")
  expect_s3_class(result, "tbl_df")
  expect_match(captured$url, "SpeciesUpload/permissions")
  expect_match(paste(httr2::req_headers(captured), collapse = " "), "test-key")
  metadata <- attr(result, "nwrspeciesr_request")
  expect_identical(metadata$method, "GET")
  expect_identical(metadata$path, "SpeciesUpload/permissions")
  expect_identical(metadata$status_code, 200L)
  expect_false(grepl("test-key", metadata$url, fixed = TRUE))
})

test_that("write functions support dry runs without an API key", {
  record <- create_species_record(
    list(refugeCode = "FF02RNVO00", taxonCode = 93710),
    dry_run = TRUE
  )
  expect_identical(record$status, "Draft")
  expect_identical(record$priorityLevel, 3)

  replacement <- list(
    refugeCode = "FF02RNVO00",
    taxonCode = 93710,
    status = "Draft",
    refugeAccepted = "Undecided",
    isSensitive = "No"
  )
  expect_identical(
    replace_species_record(replacement, dry_run = TRUE),
    replacement
  )
  expect_length(
    create_species_records(
      list(list(refugeCode = "FF02RNVO00", taxonCode = 93710)),
      dry_run = TRUE
    ),
    1L
  )
  expect_identical(
    replace_species_records(list(replacement), dry_run = TRUE),
    list(replacement)
  )
  expect_identical(
    add_species_evidence(
      list(
        speciesId = 481922,
        url = "https://example.gov/report/123",
        observationDate = "2026-05-14",
        datePrecisionId = 1,
        photograph = TRUE
      ),
      dry_run = TRUE
    )$photograph,
    TRUE
  )
})

test_that("dry_run must be a single non-missing logical value", {
  expect_error(
    create_species_record(
      list(refugeCode = "FF02RNVO00", taxonCode = 93710),
      dry_run = NA
    ),
    "dry_run"
  )
})

test_that("creating a record applies documented defaults", {
  captured <- NULL
  httr2::local_mocked_responses(function(req) {
    captured <<- req
    mock_json('{"speciesId":481922,"status":"Draft"}', status = 201L)
  })
  result <- create_species_record(
    list(refugeCode = "FF02RNVO00", taxonCode = 93710),
    api_key = "test-key"
  )
  body <- captured$body$data
  expect_equal(result$speciesId, 481922)
  expect_identical(body$status, "Draft")
  expect_identical(body$refugeAccepted, "Undecided")
  expect_identical(body$isSensitive, "No")
  expect_identical(body$priorityLevel, 3)
})

test_that("batch functions enforce their different limits", {
  records <- rep(list(list(refugeCode = "FF02RNVO00", taxonCode = 1)), 51)
  expect_error(create_species_records(records, api_key = "test-key"), "50")
  records <- rep(
    list(list(
      refugeCode = "FF02RNVO00",
      taxonCode = 1,
      status = "Draft",
      refugeAccepted = "Undecided",
      isSensitive = "No"
    )),
    26
  )
  expect_error(replace_species_records(records, api_key = "test-key"), "25")
})

test_that("batch functions accept the V3 boundary sizes", {
  create_records <- rep(
    list(list(refugeCode = "FF02RNVO00", taxonCode = 1)),
    50
  )
  replace_records <- rep(
    list(list(
      refugeCode = "FF02RNVO00",
      taxonCode = 1,
      status = "Draft",
      refugeAccepted = "Undecided",
      isSensitive = "No"
    )),
    25
  )
  httr2::local_mocked_responses(function(req) {
    mock_json('{"results":[]}', status = 200L)
  })
  expect_no_error(create_species_records(create_records, api_key = "test-key"))
  expect_no_error(replace_species_records(
    replace_records,
    api_key = "test-key"
  ))
})

test_that("replacement uses SpeciesManage endpoint", {
  captured <- NULL
  httr2::local_mocked_responses(function(req) {
    captured <<- req
    mock_json('{"speciesId":481922}', status = 200L)
  })
  replace_species_record(
    list(
      refugeCode = "FF02RNVO00",
      taxonCode = 93710,
      status = "Draft",
      refugeAccepted = "Undecided",
      isSensitive = "No"
    ),
    api_key = "test-key"
  )
  expect_match(captured$url, "SpeciesManage/records")
  expect_identical(captured$method, "PUT")
})

test_that("replacement batches use the SpeciesManage batch endpoint", {
  captured <- NULL
  httr2::local_mocked_responses(function(req) {
    captured <<- req
    mock_json('{"results":[]}', status = 200L)
  })
  replace_species_records(
    list(list(
      refugeCode = "FF02RNVO00",
      taxonCode = 93710,
      status = "Draft",
      refugeAccepted = "Undecided",
      isSensitive = "No"
    )),
    api_key = "test-key"
  )
  expect_match(captured$url, "SpeciesManage/records/batch")
  expect_identical(captured$method, "PUT")
  expect_length(captured$body$data$records, 1)
})

test_that("replacement batches validate every record before requesting", {
  records <- list(
    list(
      refugeCode = "FF02RNVO00",
      taxonCode = 93710,
      status = "Draft",
      refugeAccepted = "Undecided",
      isSensitive = "No"
    ),
    list(refugeCode = "FF02RNVO00", taxonCode = 93711)
  )
  expect_error(
    replace_species_records(records, api_key = "test-key"),
    "status.*refugeAccepted.*isSensitive"
  )
})

test_that("replacement requires full-replacement control fields", {
  expect_error(
    replace_species_record(
      list(refugeCode = "FF02RNVO00", taxonCode = 93710),
      api_key = "test-key"
    ),
    "status.*refugeAccepted.*isSensitive"
  )
})

test_that("evidence validates the record identifier and evidence type", {
  evidence <- list(
    speciesId = 481922,
    url = "https://example.gov/report/123",
    observationDate = "2026-05-14",
    datePrecisionId = 1,
    photograph = TRUE,
    comments = "Photograph supplied with the report."
  )
  httr2::local_mocked_responses(list(mock_json(
    '{"evidenceCode":"e.481922.1"}',
    201L
  )))
  result <- add_species_evidence(evidence, api_key = "test-key")
  expect_identical(result$evidenceCode, "e.481922.1")
  expect_error(
    add_species_evidence(
      evidence[names(evidence) != "photograph"],
      api_key = "test-key"
    ),
    "evidence type"
  )
  expect_error(
    add_species_evidence(
      c(evidence, list(refugeCode = "FF02RNVO00", taxonCode = 93710)),
      api_key = "test-key"
    ),
    "either `speciesId`"
  )
})

test_that("upload API errors include the API detail", {
  httr2::local_mocked_responses(list(mock_json(
    '{"detail":"Species already exists"}',
    409L
  )))
  expect_error(
    get_upload_permissions(api_key = "secret-key"),
    "HTTP status 409.*Species already exists",
    class = "nwrspeciesr_upload_conflict_error"
  )
})

test_that("upload API maps common HTTP statuses to condition classes", {
  cases <- list(
    `400` = "nwrspeciesr_upload_api_error",
    `403` = "nwrspeciesr_upload_permission_error",
    `404` = "nwrspeciesr_upload_not_found_error",
    `409` = "nwrspeciesr_upload_conflict_error",
    `422` = "nwrspeciesr_upload_unprocessable_error",
    `500` = "nwrspeciesr_upload_api_error"
  )

  for (status in names(cases)) {
    httr2::local_mocked_responses(list(mock_json(
      sprintf('{"detail":"failure %s"}', status),
      as.integer(status)
    )))
    expect_error(
      get_upload_permissions(api_key = "secret-key"),
      sprintf("HTTP status %s.*failure %s", status, status),
      class = cases[[status]]
    )
  }
})

test_that("upload API errors retain a package-specific class without the key", {
  httr2::local_mocked_responses(list(mock_json('{"detail":"bad key"}', 401L)))
  expect_error(
    get_upload_permissions(api_key = "secret-key"),
    class = "nwrspeciesr_upload_auth_error"
  )
})

test_that("upload functions require a non-missing API key", {
  withr::local_envvar(NWRSPECIES_API_KEY = NA_character_)
  expect_error(get_upload_permissions(), "API key")
  expect_error(get_upload_permissions(api_key = NA_character_), "API key")
})

test_that("upload requests reject a missing base URL", {
  expect_error(
    get_upload_permissions(api_key = "test-key", base_url = NA_character_),
    "non-missing character"
  )
})

test_that("record validation rejects missing numeric values and invalid priority", {
  expect_error(
    create_species_record(
      list(refugeCode = "FF02RNVO00", taxonCode = NA_real_),
      api_key = "test-key"
    ),
    "taxonCode"
  )
  expect_error(
    create_species_record(
      list(
        refugeCode = "FF02RNVO00",
        taxonCode = 93710,
        priorityLevel = NA_real_
      ),
      api_key = "test-key"
    ),
    "priorityLevel"
  )
})

test_that("evidence validation rejects missing URLs", {
  evidence <- list(
    speciesId = 481922,
    url = NA_character_,
    observationDate = "2026-05-14",
    datePrecisionId = 1,
    photograph = TRUE
  )

  expect_error(
    add_species_evidence(evidence, api_key = "test-key"),
    "http\\(s\\) URL"
  )
})

test_that("abundance validation describes both supported occurrences", {
  expect_error(
    create_species_record(
      list(
        refugeCode = "FF02RNVO00",
        taxonCode = 93710,
        occurrence = "Probably Present",
        abundance = "Rare"
      ),
      api_key = "test-key"
    ),
    "Present.*Present-Adjacent"
  )
})

test_that("upload field documentation stays synchronized with evidence validation", {
  fields <- upload_fields()
  metadata <- getFromNamespace(".nwrs_upload_evidence_fields", "nwrspeciesr")
  documented <- fields[fields$scope == "evidence", ]

  expect_identical(documented$field, metadata$field)
  expect_identical(documented$type, metadata$type)
  expect_identical(documented$allowed_values, metadata$allowed_values)
  expect_identical(documented$notes, metadata$notes)
})

test_that("upload_fields records conditional evidence requirements", {
  evidence <- upload_fields()
  evidence <- evidence[evidence$scope == "evidence", ]

  expect_match(evidence$notes[evidence$field == "speciesId"], "or")
  expect_match(evidence$notes[evidence$field == "url"], "Required")
  expect_match(evidence$notes[evidence$field == "observationDate"], "Required")
  expect_match(evidence$notes[evidence$field == "datePrecisionId"], "Required")
  expect_true(all(grepl("At least one", evidence$notes[
    evidence$field %in% c(
      "visualReport", "auralReport", "specimen", "photograph",
      "audioRecording", "videoRecording", "other"
    )
  ])))
})

test_that("upload_fields returns record and evidence reference rows", {
  fields <- upload_fields()

  expect_s3_class(fields, "tbl_df")
  expect_true(all(c("scope", "field", "allowed_values", "notes") %in% names(fields)))
  expect_true(any(fields$scope == "record"))
  expect_true(any(fields$scope == "evidence"))
  expect_match(
    fields$allowed_values[fields$field == "occurrence"],
    "Present-Adjacent"
  )
})

test_that("validate_species_record validates without making a request", {
  record <- list(refugeCode = "FF02RNVO00", taxonCode = 93710)

  expect_identical(validate_species_record(record), record)
  expect_error(
    validate_species_record(record, replace = TRUE),
    "status.*refugeAccepted.*isSensitive"
  )
  expect_error(
    validate_species_record(record, replace = c(FALSE, TRUE)),
    "single non-missing logical"
  )
})

test_that("validate_species_record preserves payload fields", {
  record <- list(
    refugeCode = "FF02RNVO00",
    taxonCode = 93710,
    occurrence = "Present",
    status = "Draft",
    refugeAccepted = "Undecided",
    isSensitive = "No"
  )

  expect_identical(
    validate_species_record(record, replace = TRUE),
    record
  )
})

test_that("upload validation reports allowed enum values", {
  expect_error(
    create_species_record(
      list(
        refugeCode = "FF02RNVO00",
        taxonCode = 93710,
        occurrence = "Not a valid occurrence"
      ),
      api_key = "test-key"
    ),
    "Allowed values are"
  )
})

test_that("upload validation handles missing enum values", {
  expect_error(
    create_species_record(
      list(
        refugeCode = "FF02RNVO00",
        taxonCode = 93710,
        occurrence = NA_character_
      ),
      api_key = "test-key"
    ),
    "non-missing character"
  )
})

test_that("evidence validation rejects missing logical values", {
  evidence <- list(
    speciesId = 481922,
    url = "https://example.gov/report/123",
    observationDate = "2026-05-14",
    datePrecisionId = 1,
    photograph = NA
  )

  expect_error(
    add_species_evidence(evidence, api_key = "test-key"),
    "non-missing logical"
  )
})

test_that("evidence validation rejects invalid dates and unknown fields", {
  evidence <- list(
    speciesId = 481922,
    url = "https://example.gov/report/123",
    observationDate = "2026-99-99",
    datePrecisionId = 1,
    photograph = TRUE
  )
  expect_error(
    add_species_evidence(evidence, api_key = "test-key"),
    "valid ISO date"
  )
  evidence$observationDate <- "2026-05-14"
  expect_error(
    add_species_evidence(
      c(evidence, list(unexpectedField = TRUE)),
      api_key = "test-key"
    ),
    "Unknown evidence field"
  )
})

test_that("evidence identifiers require scalar positive integers", {
  evidence <- list(
    speciesId = 481922,
    url = "https://example.gov/report/123",
    observationDate = "2026-05-14",
    datePrecisionId = 1,
    photograph = TRUE
  )

  for (value in list(c(1, 2), "481922", NA_real_, 1.5, -1)) {
    invalid <- evidence
    invalid$speciesId <- value
    expect_error(
      add_species_evidence(invalid, api_key = "test-key"),
      "speciesId"
    )
  }
})

test_that("evidence key identifiers require valid refuge and taxon values", {
  evidence <- list(
    refugeCode = "FF02RNVO00",
    taxonCode = 93710,
    url = "https://example.gov/report/123",
    observationDate = "2026-05-14",
    datePrecisionId = 1,
    photograph = TRUE
  )

  invalid <- evidence
  invalid$refugeCode <- c("A", "B")
  expect_error(add_species_evidence(invalid, api_key = "test-key"), "refugeCode")

  invalid <- evidence
  invalid$taxonCode <- "93710"
  expect_error(add_species_evidence(invalid, api_key = "test-key"), "taxonCode")

  invalid <- evidence
  invalid$taxonCode <- 93710.5
  expect_error(add_species_evidence(invalid, api_key = "test-key"), "taxonCode")
})

test_that("evidence comments must be non-empty scalar text", {
  evidence <- list(
    speciesId = 481922,
    url = "https://example.gov/report/123",
    observationDate = "2026-05-14",
    datePrecisionId = 1,
    photograph = TRUE
  )

  for (comments in list(NA_character_, character(), c("a", "b"), "")) {
    invalid <- evidence
    invalid$comments <- comments
    expect_error(add_species_evidence(invalid, api_key = "test-key"), "comments")
  }
})

test_that("upload_fields records conditional evidence requirements", {
  evidence <- upload_fields()
  evidence <- evidence[evidence$scope == "evidence", ]

  expect_match(evidence$notes[evidence$field == "speciesId"], "or")
  expect_match(evidence$notes[evidence$field == "url"], "Required")
  expect_match(evidence$notes[evidence$field == "observationDate"], "Required")
  expect_match(evidence$notes[evidence$field == "datePrecisionId"], "Required")
  expect_true(all(grepl("At least one", evidence$notes[
    evidence$field %in% c(
      "visualReport", "auralReport", "specimen", "photograph",
      "audioRecording", "videoRecording", "other"
    )
  ])))
})
