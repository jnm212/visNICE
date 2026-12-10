# Prune tree to branches that span the tree

Prunes the tree in such a way that only branches that span the tree
(branches that terminate in leaves) are retained. The purpose is to
reduce clutter from any plot of the tree, since it is the leaves
(document titles) that are of interest.

## Usage

``` r
span(h, ...)

# S4 method for class 'nicetree2'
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
h <- nicetree2(spanner=FALSE)
(h)
#> 
#>  total number of nodes:  1019
#>  total number of levels (excluding 0):  3
#>  number of nodes by level :
#>   0   1   2   3 
#>   1  94 271 654 
#> 
#>  Root node :  root ( root )
#>  First layer nodes : C09 V07 V03 V01 A14 N02 N01 P02 D10 N04 B03 J01 D06 A07 A04 N03 D01 M04 B02 R06 C02 M01 J04 J02 L01 A08 P01 D04 D05 D08 B01 J05 A15 C07 A05 B05 C08 H05 C01 V08 H02 D07 R05 V04 V09 A09 C03 A02 A06 A03 R03 M05 A10 P03 D02 L02 V06 G01 J06 L03 L04 C10 D09 A12 M03 R01 S03 S01 A16 D11 M09 G02 B06 N07 R07 S02 H04 C04 H01 D03 N06 N05 G03 A01 V20 V10 R02 H03 A13 M02 G04 J07 C05 A11
# make a tree with all branches present
h2 <- span(h)
(h2)
#> 
#>  total number of nodes:  761
#>  total number of levels (excluding 0):  3
#>  number of nodes by level :
#>   0   1   2   3 
#>   1  45  62 654 
#> 
#>  Root node :  root ( root )
#>  First layer nodes : C09 V03 V01 N02 N01 B03 J01 A07 N03 B02 C02 L01 A08 D05 B01 J05 A05 H05 C01 H02 V04 C03 A06 R03 M05 A10 D02 L02 L03 L04 C10 S01 A16 D11 M09 G02 B06 N07 R07 H01 N06 N05 G03 A01 G04
# keeps branches with leaves only
# this is the default action when creating a nicetree2 object
```
