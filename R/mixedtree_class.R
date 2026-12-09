#TODO: move some of these functions to ancestral nicetree class - they will then be inherited here
# NB: so far specification allows 3 levels only (3:5) or (2,3,5)

setGeneric("leaves",  function(h,  ...){print(NULL)})

#' @export
#' @rdname span
#' @param h tree object
#' @param ... other parameters
setGeneric("span",  function(h,  ...){print(NULL)})

setGeneric("parents",  function(h,  ...){print(NULL)})
# uses ATC hierarchy instead of nice hierarchy for display

#' @export
#' @title class to represent a tree with ATC hierarchy but NICE documentation nodes
#' @slot ATC bla
#' @slot whichlevs bla
setClass("mixedtree",
         representation(
           ATC="character",
           whichlevs="numeric"
         ),
         contains="nicetree"
)
# will inherit all nicetree methods

#################################

#' @export
#' @description see above
#' @rdname cutting
#' @examples
#' h2 <- mixedtree() |> cutting("L01")
#' (h2)
setMethod("cutting",
          signature=c("mixedtree"),

          function (h, nodelabel=NULL) {


            if (is.null(nodelabel)) stop("No cutting node supplied")
            if (length(nodelabel)>1) stop("When cutting supply just one node")
            if (!nodelabel %in% h@lab) stop("This cutting node is not in the tree")

            dataf <- as(h, "data.frame")

            ref_node <- unique(filter(dataf, lab==nodelabel)$node)

            child_nodes <- filter(dataf, pnode==ref_node)$node
            dataf <-  filter(dataf, pnode %in% child_nodes | pnode==ref_node | node==ref_node)
            # ... because some of these nodes will have parents (child_nodes) whose own parent is *not* the ref_node

            dataf$pnode[dataf$lab==nodelabel] <- 0 #dataf$node[dataf$lab=="0"]

            h2 <- new("mixedtree",
                      ATC = dataf$ATC,
                      whichlevs = h@whichlevs,
                      pnode = dataf$pnode,
                      node = dataf$node,
                      lab = dataf$lab,
                      text = dataf$text,
                      lev = dataf$lev,
                      doctype = dataf$doctype,
                      Nnode = length(dataf$node)-1
            )

            return(h2)
          }
)

####################################

#' @export
#' @rdname plot
#' @param x a tree object
#' @param y not used
#' @param ... arguments above
#' @examples
#' h2 <- mixedtree()
#' cutting(h2, "L01") |> plot(circle=FALSE)
setMethod("plot",
          "mixedtree",
          function(x, ...) {
            callNextMethod(x=x,
                           ...,
                           plotcheck=FALSE)
            # atc hierarchy is small for this - don't need to prevent full plot


          })

#############################
## constructor

#' @export
#' @title constructor for mixedtree objects
#' @details make a mixedtree
#' @param whichlevs currently a choice of ATC levels (2,3,5) or (3,4,5)
#' @param spanner whether to return a tree containing only branches with leaves (default is TRUE)
#' @param verbose whether to print details of processing to console (default is FALSE)
#' @returns an object of class mixedtree
#' @examples
#' h <- mixedtree() #uses default ATC levels c(2,3,5)
#' h2 <- mixedtree(whichlevs=c(3,4,5)) # alternative choice of levels
#'
mixedtree <- function(whichlevs=c(2,3,5),
                      spanner=TRUE,
                      verbose=FALSE) {

  if (!identical(whichlevs, c(3,4,5)) & !identical(whichlevs, c(2,3,5))) stop("respecify levels for mixedtree")
  # TODO: nlev=3 so far but might want to allow e.g. 2:5

  # h <- visATC::atctree(schema="therapeutic")
  # dfh <- as(h, "data.frame")
  # abandoned in favour of following:

  dfh <- make_ATC_df(whichlevs=whichlevs)
  # should be able to access ATCdata which is included in sysdata.rda in this package
  # make_ATC_df() is pulled from visATC (not one of its exported functions so using a copy)
  # don't want to import anything else from visATC because of similarity of function names

  subdf1 <- dfh |>
    filter(lev<5) |>
    mutate(TA_code=NA)

  subdf2 <- dplyr::right_join(filter(dfh, lev==5),
                              link_atc, by="ATC")
  # need to link codes using dataframe link_atc
  # subset level 5 of tree to just those w/ nice docs associated

  subdf <- dplyr::bind_rows(subdf1, subdf2)

  rm(subdf1, subdf2, dfh)

  subdf <- left_join(subdf, TAs,
                     by="TA_code") #get the title and verbose type


  subdf$combin <- purrr::map_chr(subdf$Title,
                                 .f=function(x) {
                                   #   x <- gsub("<96>"," ",y)
                                   if (is.na(x)) {
                                     return(FALSE)
                                   } else {
                                     x <- substr(x,1,regexpr("for", x)-1)
                                     length(stringr::str_split_1(x, " "))>2
                                   }
                                 })
  # guess whether its a combination treatment or not: if more than two words before 'for'
  # if (verbose==TRUE)  print(paste("Removing", nrow(filter(subdf, combin==TRUE)), "records with suspected combination treatments"))
  # subdf <- dplyr::filter(subdf, combin==FALSE | is.na(combin))

  if (verbose==TRUE) {
    print(paste("Records with unresolved ATC code (will be removed)"))
    print("This includes the following TAs:")

    with(filter(subdf, is.na(ATC), reptype=="TA"),
         print(paste(TA_code, ":", Title)))
  }

  subdf <- subdf |>
    filter(!is.na(ATC))


  # transpose ATC levels  atctree to (1,2,3) for mixedtree:
  subdf <- subdf |>
    mutate(lev=forcats::as_factor(lev))
  subdf <- subdf |>
    mutate(lev=forcats::lvls_revalue(subdf$lev, as.character(0:3))) |>
    mutate(lev=as.numeric(lev)-1)

  subdf <- subdf |>
    mutate(lab=if_else(lev==3, TA_code, ATC))   # change leaf nodes from atccode to nicedoc name

  subdf <- subdf |>
    mutate(text=if_else(lev==3, Title, text)) |>  # replace with title at level 3
   # mutate(text=if_else(lev!=3, ATCtxt, text)) |> # replace with ATC info at other levels
    mutate(text=if_else(combin==TRUE, paste("*",text), text)) |>
    rename(doctype=reptype)

  subdf <- arrange(subdf, lev, text)

  subdf$lab[subdf$lab=="0"] <- "root"

  h <- new("mixedtree",
            ATC = subdf$ATC,
            pnode = subdf$pnode,
            node = subdf$node,
            lab = subdf$lab,
            text = subdf$text,
            lev = subdf$lev,
            doctype = subdf$doctype,
            whichlevs=whichlevs,
            Nlev=3, #number of levels excluding 0
            Nnode = length(subdf$node)-1    # don't count the root node
  )



  if (spanner==TRUE) {

    if (verbose==TRUE)  {
      print("*******************************")
      print("Applied function to remove branches with no leaves (that is, no NICE documents)")
      print("Before:")
      print(h)
      print("After:")
      print(span(h))
    }
    h <- span(h)
  }

  return(h)

}

######################################################

setMethod("leaves", "mixedtree",
          function(h) {
            return(h@lab[h@lev==max(h@lev)])
          }

)

###################################


#' @export
#' @title Prune tree to branches that span the tree
#' @description Prunes the tree in such a way that only branches that span the tree (branches that terminate in leaves) are retained.
#' The purpose is to reduce clutter from any plot of the tree, since it is the leaves (document titles) that are of interest.
#' @rdname span
#' @param h a tree object
#' @param complement return the tree complement instead (default is FALSE)
#' @examples
#' h <- mixedtree(spanner=FALSE)
#' (h)
#' # make a tree with all branches present
#' h2 <- span(h)
#' (h2)
#' # keeps branches with leaves only
#' # this is the default action when creating a mixedtree object
#'
setMethod("span", "mixedtree",
          function(h, complement=FALSE) {

            subdf <- as(h, "data.frame")

            # find the nodes without leaves:

            p1 <- filter(subdf, lev==3)$ATC #leaves
            p2 <- parents(h,p1) #parents of level 3
            p3 <- parents(h,p2) # parents of level 2

            if (complement==FALSE) {
              subdf <- filter(subdf, ATC %in% c("0",p1,p2,p3)) #keep only those nodes present
            } else {
              subdf <- filter(subdf, !ATC %in% c(p1,p2,p3)) #keep only those nodes not present
            }

            h2 <- new("mixedtree",
                      ATC = subdf$ATC,
                      pnode = subdf$pnode,
                      node = subdf$node,
                      lab = subdf$lab,
                      text = subdf$text,
                      lev = subdf$lev,
                      doctype = subdf$doctype,
                      whichlevs = h@whichlevs,
                      Nlev=3, #number of levels excluding 0
                      Nnode = length(subdf$node)-1    # don't count the root node
            )

            return(h2)
          }
)

######################################
setMethod("parents", "mixedtree",
          function(h, nodes) {

            if (any(diff(nchar(nodes)))!=0) stop("nodes of different lengths specified")

            #   if (intree(h,node)==FALSE) stop("Specified node not in this tree")

            levlen <- c(1,3,4,5,7)[h@whichlevs] # lengths of labels in each level

            nodelev <- which(levlen==nchar(nodes[1])) # level of active node

            ret <- sapply(nodes, function(x) substr(x, 1, levlen[nodelev-1]))

            return(ret) #parent node
          })

##################################


setAs("mixedtree", "data.frame",
      function(from) {

        df <- data.frame(ATC=from@ATC,
                         lab=from@lab,
                         text=from@text,
                         node=from@node,
                         lev=from@lev,
                         pnode=from@pnode,
                         doctype=from@doctype
        )

        return(df)
      })

##################################################

#' @export
#' @rdname show
setMethod("show",
          "mixedtree",
          function(object) {
            callNextMethod(object)
          }
          )


