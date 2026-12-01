# Package-level defaults. Update if the API base URL or version changes.
.nwrs_base_url <- "https://iris.fws.gov/APPS/SpeciesAPI/api/"
.nwrs_api_version <- "1.0"
.nwrs_user_agent <- "nwrspeciesr (https://github.com/USFWS/nwrspeciesr)"

nwrs_request_metadata <- function(
  request,
  response,
  path = NULL,
  query = list(),
  base_url = NULL
) {
  list(
    method = if (is.null(request$method)) "GET" else request$method,
    url = request$url,
    path = path,
    query = purrr::compact(query),
    base_url = base_url,
    status_code = httr2::resp_status(response),
    retrieved_at = format(Sys.time(), tz = "UTC", usetz = TRUE),
    package_version = as.character(utils::packageVersion("nwrspeciesr"))
  )
}

nwrs_set_request_metadata <- function(x, metadata) {
  attr(x, "nwrspeciesr_request") <- metadata
  x
}

nwrs_is_transient <- function(resp) {
  httr2::resp_status(resp) == 429L || httr2::resp_status(resp) >= 500L
}

nwrs_perform <- function(request) {
  tryCatch(
    httr2::req_perform(request),
    error = function(error) {
      rlang::abort(
        "The NWRSpecies API request failed.",
        class = "nwrspeciesr_api_error",
        parent = error,
        call = rlang::caller_env()
      )
    }
  )
}

nwrs_perform <- function(request) {
  request <- httr2::req_error(request, is_error = function(response) FALSE)
  response <- tryCatch(
    httr2::req_perform(request),
    error = function(error) {
      rlang::abort(
        "The NWRSpecies API request failed.",
        class = "nwrspeciesr_api_error",
        parent = error,
        call = rlang::caller_env()
      )
    }
  )
  status <- httr2::resp_status(response)
  if (status < 200L || status >= 300L) {
    response_body <- tryCatch(
      httr2::resp_body_json(response, simplifyVector = TRUE),
      error = function(error) NULL
    )
    rlang::abort(
      sprintf("NWRSpecies API returned HTTP status %s.", status),
      class = "nwrspeciesr_api_error",
      status_code = status,
      response_body = response_body,
      call = rlang::caller_env()
    )
  }
  response
}

#' Perform a GET request against the NWRSpecies API
#'
#' Internal helper that builds a request, drops empty query parameters,
#' retries transient failures, and returns the parsed response body as a tibble.
#'
#' @param path Character scalar. Path appended to `base_url`.
#' @param query Named list of query parameters. `NULL` elements are dropped.
#' @param base_url Character scalar. API base URL.
#'
#' @return A tibble of the parsed response body.
#' @keywords internal
#' @noRd
nwrs_get <- function(path, query = list(), base_url = .nwrs_base_url) {
  request <- httr2::request(base_url) |>
    httr2::req_url_path_append(path) |>
    httr2::req_url_query(!!!purrr::compact(query)) |>
    httr2::req_headers(Accept = "application/json") |>
    httr2::req_user_agent(.nwrs_user_agent) |>
    httr2::req_timeout(60) |>
    httr2::req_retry(max_tries = 3, is_transient = nwrs_is_transient)

  response <- nwrs_perform(request)
  body <- httr2::resp_body_json(response, simplifyVector = TRUE)

  result <- nwrs_as_tibble(body)
  nwrs_set_request_metadata(
    result,
    nwrs_request_metadata(
      request,
      response,
      path = path,
      query = query,
      base_url = base_url
    )
  )
}

#' Coerce a parsed NWRSpecies body to a tibble
#'
#' Accepts a data frame, a list wrapping records under one element, an empty
#' result, or an atomic vector, and returns a tibble.
#'
#' @param body Parsed JSON body from `nwrs_get()`.
#'
#' @return A tibble.
#' @keywords internal
#' @noRd
nwrs_as_tibble <- function(body) {
  if (is.data.frame(body)) {
    return(tibble::as_tibble(body))
  }

  if (is.list(body)) {
    if (length(body) == 0L) {
      return(tibble::tibble())
    }

    df <- purrr::detect(body, is.data.frame)
    if (!is.null(df)) {
      return(tibble::as_tibble(df))
    }

    records <- purrr::detect(
      body,
      function(x) {
        is.list(x) && length(x) > 0L && all(purrr::map_lgl(x, is.list))
      }
    )
    if (!is.null(records)) {
      return(purrr::list_rbind(purrr::map(records, tibble::as_tibble)))
    }
  }

  if (length(body) == 0L) {
    return(tibble::tibble())
  }

  if (is.atomic(body)) {
    return(tibble::tibble(value = body))
  }

  rlang::abort(
    "The NWRSpecies API returned an unsupported response shape.",
    class = "nwrspeciesr_schema_error",
    call = rlang::caller_env()
  )
}
