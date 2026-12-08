# take a cutting from a tree (object of class mixedtree)

A subtree is formed with the specified node at the root. This is a
'cutting': all nodes that are not descendents of the specified node are
eliminated. The function returns a (smaller) tree (object of class
mixedtree), with the specified node as the root.

## Usage

``` r
# S4 method for class 'mixedtree'
cutting(h, nodelabel = NULL)
```

## Arguments

- h:

  an object of class mixedtree

- nodelabel:

  node of interest

## Value

object of class mixedtree
