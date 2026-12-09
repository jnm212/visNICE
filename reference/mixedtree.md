# constructor for mixedtree objects

constructor for mixedtree objects

## Usage

``` r
mixedtree(whichlevs = c(2, 3, 5), spanner = TRUE, verbose = FALSE)
```

## Arguments

- whichlevs:

  currently a choice of ATC levels (2,3,5) or (3,4,5)

- spanner:

  whether to return a tree containing only branches with leaves (default
  is TRUE)

- verbose:

  whether to print details of processing to console (default is FALSE)

## Value

an object of class mixedtree

## Details

make a mixedtree

## Examples

``` r
h <- mixedtree() #uses default ATC levels c(2,3,5)
h2 <- mixedtree(whichlevs=c(3,4,5)) # alternative choice of levels
```
