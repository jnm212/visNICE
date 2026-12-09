# take a cutting from a tree

A subtree is formed with the specified node at the root. This is a
'cutting': all nodes that are not descendents of the specified node are
eliminated. The function returns a (smaller) tree, with the specified
node as the root.

see above

## Usage

``` r
cutting(h, ...)

# S4 method for class 'nicetree'
cutting(h, nodelabel = NULL)

# S4 method for class 'mixedtree'
cutting(h, nodelabel = NULL)
```

## Arguments

- h:

  an object of class nicetree or mixedtree

- ...:

  other parameters

- nodelabel:

  node of interest

## Value

object of class nicetree or mixedtree

## Examples

``` r
h <- nicetree()
(h)
#> 
#>  total number of nodes:  4881
#>  total number of levels (excluding 0):  
#>  number of nodes by level :
#>    0    1    2    3 
#>    1   16  176 4689 
#> 
#>  Root node :  root ( root )
#>  First layer nodes : BLOODA CANCER CARDIO DIABET DIGEST FERTIL GYNAEC INFECT KIDNEY LIVERC MENTAL MUSCUL NEUROL RESPIR SKINCO UROLOG
subh <- cutting(h, "CANCER")
(subh)
#> 
#>  total number of nodes:  883
#>  total number of levels (excluding 0):  
#>  number of nodes by level :
#>   1   2   3 
#>   1  27 856 
#> 
#>  Root node :  CANCER ( Cancer )
#>  First layer nodes : Bltc Blddc Babmc Brnc Brsc Crvc Clrc Cmoc Endc Gbct Hanc Lvrcnc Lngc Mtst Nrnt Ospc Ovrc Pncc Patc Prtc Prsc Rnlc Srcm Skncnc Stmc Thyc Uatc
h2 <- mixedtree() |> cutting("L01")
#> Error in (function (cond) .Internal(C_tryCatchHelper(addr, 1L, cond)))(structure(list(message = c(i = "In index: 1."),     trace = structure(list(call = list(cutting(mixedtree(), "L01"),         mixedtree(), purrr::map_chr(subdf$Title, .f = function(x) {            if (is.na(x)) {                return(FALSE)            }            else {                x <- substr(x, 1, regexpr("for", x) - 1)                length(stringr::str_split_1(x, " ")) > 2            }        }), map_("character", .x, .f, ..., .progress = .progress),         with_indexed_errors(i = i, names = names, error_call = .purrr_error_call,             call_with_cleanup(map_impl, environment(), .type,                 .progress, n, names, i)), withCallingHandlers(expr,             error = function(cnd) {                if (i == 0L) {                }                else {                  message <- c(i = "In index: {i}.")                  if (!is.null(names) && !is.na(names[[i]]) &&                     names[[i]] != "") {                    name <- names[[i]]                    message <- c(message, i = "With name: {name}.")                  }                  else {                    name <- NULL                  }                  cli::cli_abort(message, location = i, name = name,                     parent = cnd, call = error_call, class = "purrr_error_indexed")                }            }), call_with_cleanup(map_impl, environment(), .type,             .progress, n, names, i), .handleSimpleError(`<fn>`,             "Can't coerce from a logical value to a string.",             base::quote(NULL)), h(simpleError(msg, call)), cli::cli_abort(message,             location = i, name = name, parent = cnd, call = error_call,             class = "purrr_error_indexed"), rlang::abort(message,             ..., call = call, use_cli_format = TRUE, .frame = .frame)),         parent = c(0L, 0L, 2L, 3L, 4L, 5L, 4L, 0L, 8L, 9L, 10L        ), visible = c(TRUE, TRUE, TRUE, TRUE, TRUE, TRUE, TRUE,         FALSE, FALSE, FALSE, FALSE), namespace = c("visNICE",         "visNICE", "purrr", "purrr", "purrr", "base", "purrr",         "base", "purrr", "cli", "rlang"), scope = c("::", "::",         "::", ":::", ":::", "::", ":::", "::", "local", "::",         "::"), error_frame = c(FALSE, FALSE, TRUE, FALSE, FALSE,         FALSE, FALSE, FALSE, FALSE, FALSE, FALSE)), row.names = c(NA,     -11L), version = 2L, class = c("rlang_trace", "rlib_trace",     "tbl", "data.frame")), parent = structure(list(message = "Can't coerce from a logical value to a string.",         call = NULL), class = c("simpleError", "error", "condition"    )), location = 1L, name = NULL, rlang = list(inherit = TRUE),     call = purrr::map_chr(subdf$Title, .f = function(x) {        if (is.na(x)) {            return(FALSE)        }        else {            x <- substr(x, 1, regexpr("for", x) - 1)            length(stringr::str_split_1(x, " ")) > 2        }    }), use_cli_format = TRUE), class = c("purrr_error_indexed", "rlang_error", "error", "condition"))): error in evaluating the argument 'h' in selecting a method for function 'cutting': ℹ In index: 1.
#> Caused by error:
#> ! Can't coerce from a logical value to a string.
(h2)
#> Error: object 'h2' not found
```
