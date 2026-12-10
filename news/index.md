# Changelog

## visNICE (development version)

### Major changes

- Created an additional class `nicetree2` which, instead of the NICE
  hierarchy, uses part of the ATC hierarchy to organise the results.
  This class inherits from nicetree and has similar methods including
  `cutting` and `plot`.

- Within the tree the treatments within the document name are linked to
  an ATC code where possible.

- This class has an associated method (`span`) that is used to prune out
  branches with no leaves. This is because there are many ATC branches
  which don’t have associated NICE documents, and would clutter up the
  graphs.

## visNICE 1.0.0

CRAN release: 2026-11-25

- Initial CRAN submission.
