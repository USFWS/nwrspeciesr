test_that("get_species_categories returns a tibble of values", {
  httr2::local_mocked_responses(list(mock_json(sample_categories_json)))

  res <- get_species_categories()

  expect_s3_class(res, "tbl_df")
  expect_true("Bird" %in% res[[1]])
})

test_that("get_species_occurrences hits the (misspelled) occurences path", {
  captured <- NULL
  httr2::local_mocked_responses(function(req) {
    captured <<- req
    mock_json(sample_occurrences_json)
  })

  res <- get_species_occurrences()

  expect_match(captured$url, "SpeciesList/occurences")
  expect_s3_class(res, "tbl_df")
})


test_that("lookup functions validate api_version consistently", {
  for (fun in list(get_species_categories, get_species_occurrences)) {
    expect_error(fun(api_version = NA_character_), "non-missing")
    expect_error(fun(api_version = character()), "single")
    expect_error(fun(api_version = c("1.0", "2.0")), "single")
    expect_error(fun(api_version = ""), "non-missing")
  }
})

test_that("lookup functions pass api_version to the request", {
  captured <- NULL
  httr2::local_mocked_responses(function(req) {
    captured <<- req
    mock_json(sample_categories_json)
  })

  get_species_categories(api_version = "2.0")

  expect_match(captured$url, "api-version=2\\.0")
})

test_that("lookup requests include JSON headers and the API version", {
  captured <- NULL
  httr2::local_mocked_responses(function(req) {
    captured <<- req
    mock_json(sample_occurrences_json)
  })

  get_species_occurrences(api_version = "2.0")

  expect_match(captured$url, "SpeciesList/occurences")
  expect_match(captured$url, "api-version=2\\.0")
  expect_match(paste(httr2::req_headers(captured), collapse = " "), "application/json")
})

test_that("API errors have a package-specific class", {
  httr2::local_mocked_responses(list(mock_json("{}", status = 400L)))

  expect_error(
    get_species_categories(),
    class = "nwrspeciesr_api_error"
  )
})

test_that("API errors retain status and response details", {
  httr2::local_mocked_responses(list(mock_json(
    '{"detail":"invalid category request"}',
    status = 400L
  )))

  error <- tryCatch(
    get_species_categories(),
    error = identity
  )

  expect_s3_class(error, "condition")
  expect_s3_class(error, "nwrspeciesr_api_error")
  expect_identical(error$status_code, 400L)
  expect_identical(error$response_body$detail, "invalid category request")
})
