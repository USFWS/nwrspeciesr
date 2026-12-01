test_that("get_species_list parses a bare JSON array into a tibble", {
  httr2::local_mocked_responses(list(mock_json(sample_species_json)))

  res <- get_species_list(region_number = 1, category_name = "Bird")

  expect_s3_class(res, "tbl_df")
  expect_equal(nrow(res), 2L)
  expect_true(all(
    c("SpeciesID", "ScientificName", "Occurrence") %in% names(res)
  ))
  expect_equal(res$ScientificName[[1]], "Branta canadensis")
  metadata <- attr(res, "nwrspeciesr_request")
  expect_identical(metadata$method, "GET")
  expect_identical(metadata$path, "SpeciesList/items")
  expect_identical(metadata$query$RegionNumber, 1)
  expect_identical(metadata$status_code, 200L)
  expect_match(metadata$retrieved_at, "UTC$")
})

test_that("get_species_list drops NULL query parameters", {
  captured <- NULL
  httr2::local_mocked_responses(function(req) {
    captured <<- req
    mock_json(sample_species_json)
  })

  get_species_list(refuge_code = "FF08RANH00")

  # RefugeCode and api-version present; unused filters absent.
  expect_match(captured$url, "RefugeCode=FF08RANH00")
  expect_match(captured$url, "api-version=1\\.0")
  expect_no_match(captured$url, "RegionNumber")
  expect_no_match(captured$url, "CategoryName")
})

test_that("get_species_list hits the correct path", {
  captured <- NULL
  httr2::local_mocked_responses(function(req) {
    captured <<- req
    mock_json(sample_species_json)
  })

  get_species_list()

  expect_match(captured$url, "SpeciesList/items")
})

test_that("empty result set returns a 0-row tibble without a spurious column", {
  httr2::local_mocked_responses(list(mock_json("[]")))

  res <- get_species_list(refuge_code = "FF00RNONE0")

  expect_s3_class(res, "tbl_df")
  expect_equal(nrow(res), 0L)
  expect_false("value" %in% names(res))
})

test_that("invalid enumerated arguments error locally before any request", {
  # No mocked response registered; a request would error differently.
  expect_error(get_species_list(category_name = "Birds"), "Birds")
  expect_error(get_species_list(occurrence = "Maybe"), "Maybe")
  expect_error(get_species_list(sort_by = "Scientific"), "Scientific")
})

test_that("enumerated arguments match case-insensitively and normalize", {
  captured <- NULL
  httr2::local_mocked_responses(function(req) {
    captured <<- req
    mock_json(sample_species_json)
  })

  get_species_list(
    category_name = "bird",
    occurrence = "present",
    sort_by = "sci"
  )

  # Normalized to the API's canonical casing.
  expect_match(captured$url, "CategoryName=Bird")
  expect_match(captured$url, "Occurrence=Present")
  expect_match(captured$url, "SortBy=Sci")
})


test_that("invalid scalar and range arguments fail locally", {
  expect_error(get_species_list(region_number = 9), "1 through 8")
  expect_error(get_species_list(region_number = 1.5), "integer")
  expect_error(get_species_list(rows_per_page = 0), "positive integer")
  expect_error(get_species_list(page_number = c(1, 2)), "positive integer")
  expect_error(get_species_list(api_version = NA_character_), "non-missing")
  expect_error(get_species_list(category_name = c("Bird", "Fish")), "single")
})

test_that("itis_tsn requires a positive integer", {
  for (value in list(-1, 0, 1.5, Inf, -Inf, NaN)) {
    expect_error(get_species_list(itis_tsn = value), "positive integer")
  }
  expect_error(get_species_list(itis_tsn = c(1, 2)), "single")
  expect_error(get_species_list(itis_tsn = "1.5"), "positive integer")
  expect_error(get_species_list(itis_tsn = "0"), "positive integer")
})


test_that("wrapped record lists are converted to a tibble", {
  body <- list(
    items = list(
      list(id = 1, name = "one"),
      list(id = 2, name = "two")
    )
  )

  result <- nwrs_as_tibble(body)

  expect_s3_class(result, "tbl_df")
  expect_equal(result$id, c(1, 2))
  expect_equal(result$name, c("one", "two"))
})


test_that("unsupported response shapes raise a schema error", {
  expect_error(
    nwrs_as_tibble(list(metadata = list(version = 1))),
    class = "nwrspeciesr_schema_error"
  )
})

test_that("unexpected valid JSON scalar responses are parsed", {
  result <- nwrs_as_tibble(c("one", "two"))

  expect_s3_class(result, "tbl_df")
  expect_identical(result$value, c("one", "two"))
})
