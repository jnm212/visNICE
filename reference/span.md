# Prune tree to branches that span the tree

Prunes the tree in such a way that only branches that span the tree
(branches that terminate in leaves) are retained. The purpose is to
reduce clutter from any plot of the tree, since it is the leaves
(document titles) that are of interest.

## Usage

``` r
span(h, ...)

# S4 method for class 'mixedtree'
span(h, complement = FALSE)
```

## Arguments

- h:

  a tree object

- ...:

  other parameters

- complement:

  return the tree complement instead (default is FALSE)

## Examples

``` r
h <- mixedtree(spanner=FALSE)
#> Error in purrr::map_chr(subdf$Title, .f = function(x) {    if (is.na(x)) {        return(FALSE)    }    else {        x <- substr(x, 1, regexpr("for", x) - 1)        length(stringr::str_split_1(x, " ")) > 2    }}): ℹ In index: 1.
#> Caused by error:
#> ! Can't coerce from a logical value to a string.
(h)
#> Error: object 'h' not found
# make a tree with all branches present
h2 <- span(h)
#> Error in h(simpleError(msg, call)): error in evaluating the argument 'h' in selecting a method for function 'span': object 'h' not found
(h2)
#> Error: object 'h2' not found
# keeps branches with leaves only
# this is the default action when creating a mixedtree object
```
