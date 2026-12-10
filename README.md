
<!-- README.md is generated from README.Rmd. Please edit that file -->

# visNICE

<!-- badges: start -->

[![R-CMD-check](https://github.com/jnm212/visNICE/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/jnm212/visNICE/actions/workflows/R-CMD-check.yaml)
<!-- badges: end -->

The goal of visNICE is to display the a list publications produced by
NICE (UK National Institute for Health and Care Excellence) in the form
of network graphs. The list of publications can be found (and browsed
with list boxes) at:

<https://www.nice.org.uk/guidance/conditions-and-diseases>

visNICE relates these results in a network form on a graph form as an
alternative means of browsing.

Each NICE report has a prefix which indicates its type, as follows:

- NG - Nice Guidance
- TA - Technology Assessment
- HST - Highly Specialised Technology
- CSG - Cancer Service Guideline
- HTG - HealthTech Guidance
- CG - Clinical Guideline

The current version of visNICE organises the networks in two ways,
either.

- in the hierarchy produced by NICE (with associated class `nicetree`).

- in a hierarchy determined by the Anatomical Therapeutic Classification
  (ATC) System, using a 3 level subset of the available 5 levels (with
  associated class `nicetree2`).

## Installation

You can install the development version of visNICE from
[GitHub](https://github.com/) with:

``` r
# install.packages("pak")
pak::pak("jnm212/visNICE")
```

## Examples

First we make a tree that holds all the information. Typing the name of
the tree gives a summary of the hierarchy, including a list of nodes in
the first layer:

``` r
library(visNICE)

h <- nicetree() # organised by NICE hierarchy
(h) # summarise
#> 
#>  total number of nodes:  4881
#>  total number of levels (excluding 0):  
#>  number of nodes by level :
#>    0    1    2    3 
#>    1   16  176 4689 
#> 
#>  Root node :  root ( root )
#>  First layer nodes : BLOODA CANCER CARDIO DIABET DIGEST FERTIL GYNAEC INFECT KIDNEY LIVERC MENTAL MUSCUL NEUROL RESPIR SKINCO UROLOG
```

We could plot the whole tree, but because that operation is too
time-consuming, visNICE restricts the full-tree plot to the top layers.

``` r
plot(h) 
#> Plotting the whole tree is too time-consuming; restricting to upper levels
#> Remember you can hover over nodes to see text
```

<img src="man/figures/README-firstplot-1.png" width="100%" />

Now we can take a ‘cutting’ from the tree, which means there is less
information to display, and the whole cutting or subtree will be shown.
Here we choose urological conditions (UROLOG) as the root node. First we
make a new smaller tree with the cutting command, summarise it, and then
plot it. When used interactively, hovering over the nodes in the tree
would show the listed reports.

``` r
h_uro <- cutting(h, "UROLOG")
h_uro
#> 
#>  total number of nodes:  156
#>  total number of levels (excluding 0):  
#>  number of nodes by level :
#>   1   2   3 
#>   1   7 149 
#> 
#>  Root node :  UROLOG ( Urological conditions )
#>  First layer nodes : Blddc Luts Patc Prsc Rnlc Urni Urti
plot(h_uro)
#> Remember you can hover over nodes to see text
```

<img src="man/figures/README-example2-1.png" width="100%" />

You might want to look at a ‘more specific’ node. Here we use an
alternative command with a pipe (\|\>), to avoid creating an extra
object (the smaller tree).

``` r

cutting(h, "Prsc") |> plot()
#> Remember you can hover over nodes to see text
```

<img src="man/figures/README-example3-1.png" width="100%" />

Alternatively we can organise the hierarchy using the ATC system, which
has potentially more informative as it has 5 levels. At the present
time, *visNICE* allows for two options using a three-level hierarchy
taken from the ATC (levels (3,4,5) or levels (2,3,5)).

Using the ATC system requires matching the NICE document to an ATC code
and a match is not guaranteed. All known unmatched documents can be
reported to the console with the `verbose` argument, but they’re not
plotted. Some drugs can be members of more than one ATC group.

Also, at the present time combination therapies (which would match
one-to-many to ATC codes) are dealt with by assuming the first drug in
the report is the primary therapy and only this is matched to the ATC.
The system makes an automated guess at what are combination therapies
based on the report title, and these are marked with an asterisk in the
leaf labels of the plots.

``` r

h2a <- nicetree2(whichlevs=c(2,3,5)) 
# the class <nicetree2> uses the ATC hierarchy
#default uses ATC levels 2,3,5
(h2a) #summary
#> 
#>  total number of nodes:  761
#>  total number of levels (excluding 0):  3
#>  number of nodes by level :
#>   0   1   2   3 
#>   1  45  62 654 
#> 
#>  Root node :  root ( root )
#>  First layer nodes : C09 V03 V01 N02 N01 B03 J01 A07 N03 B02 C02 L01 A08 D05 B01 J05 A05 H05 C01 H02 V04 C03 A06 R03 M05 A10 D02 L02 L03 L04 C10 S01 A16 D11 M09 G02 B06 N07 R07 H01 N06 N05 G03 A01 G04

h2b <- nicetree2(whichlevs=c(3,4,5))
# alternative choice of levels
(h2b) #summary
#> 
#>  total number of nodes:  846
#>  total number of levels (excluding 0):  3
#>  number of nodes by level :
#>   0   1   2   3 
#>   1  62 130 654 
#> 
#>  Root node :  root ( root )
#>  First layer nodes : C03D L01A V03A V01A N01A H01A H05B C01B N06A N03A S01E S01A L01B N02C A08A D05A N05A B01A A05A A10B H02A L01D J05A M05B A06A N07B L02B N05C H01C L03A L04A A07A A07E C10A L01F S01L C09X A16A B03X C02K L01X J01D C01E D11A V04C C03X M09A A10X G02C B06A N07X R07A G03X R03D H05A L01C D02B L01E N06B A01A G04B B02B

h2a |> plot()
#> Remember you can hover over nodes to see text
```

<img src="man/figures/README-ATC-intro-1.png" width="100%" />

``` r
h2b |> plot(circle=F)
#> Remember you can hover over nodes to see text
```

<img src="man/figures/README-ATC-intro-2.png" width="100%" />

As before, we can take a cutting from the tree to see a subset:

``` r
cutting(h2a,"L01") |> plot()
#> Remember you can hover over nodes to see text
```

<img src="man/figures/README-ATC-example1-1.png" width="100%" />
