#TODO: move some of these functions to ancestral nicetree class - they will then be inherited here
# NB: so far specification allows 3 levels only (3:5) or (2,3,5)

setGeneric("leaves",  function(h,  ...){print(NULL)})
setGeneric("span",  function(h,  ...){print(NULL)})
setGeneric("parents",  function(h,  ...){print(NULL)})
# uses ATC hierarchy instead of nice hierarchy for display

setClass("nicetree2",
         representation(
           ATC="character",
           whichlevs="numeric"
         ),
         contains="nicetree"
)
# will inherit all nicetree methods

##############################

# same as nicetree method apart from
# (1) disablement of plotting full tree below
# (2) changed centrality parameter to cent=3-x@lev)
# TODO: just modify nicetree method and then can delete this
setMethod("plot",
          signature=c("nicetree2"),

          function(x, circle=TRUE, add_text=FALSE,
                   leaf_label=FALSE, stem_label=TRUE,
                   TAs_only=TRUE,
                   include_names=FALSE,
                   text_size=10, text_angle=45,
                   width=500, height=500, hover_msg=TRUE) {
            ##########
            #           if (identical(unique(x@lev),c(0,1,2,3))) {
            #             message("Plotting the whole tree is too time-consuming; restricting to upper levels")
            #             x <- cutting(x, "root")
            #           } # dont want to plot everything
            ##########

            if (hover_msg) message("Remember you can hover over nodes to see text")

            if (add_text==FALSE) {
              labvec <- x@lab
            } else {
              labvec <- x@text
            }

            if (leaf_label==FALSE) {
              labvec[x@lev==max(unique(x@lev))] <- ""
            }
            if (stem_label==FALSE) {
              labvec[x@lev!=max(unique(x@lev))] <- ""
            }

            nV <- length(x@node) #, na.rm=TRUE) #number of vertices
            #        V <- 1:nV #vertices

            A <- matrix(0,nrow=nV, ncol=nV)
            for (ii in 1:nV) {
              A[ii, which(x@node==x@pnode[ii])] <- 1
            }
            #create adjacency matrix

            G <- igraph::graph.adjacency(A)

            if (circle) {

          #  grp <- x@pnode
          #  grp[x@lev<3] <- 1 #only define groups for higher levels
          #   L <- graphlayouts::layout_with_centrality_group(G,
          #                                                  cent=3-x@lev+1,
          #                                                   group=grp, shrink=5)

            L <- graphlayouts::layout_with_centrality(G, cent=3-x@lev)  #, cent=c(8.2,8,6,5,3,1)[x@lev+1])

              Xn <- L[,1]
              Yn <- L[,2]

            } else {
              L <- igraph::layout_with_sugiyama(G, layers=x@lev) #, layers=c(1,2,5,7,8,9)[x@lev+1])
              Xn <- L$layout[,1]
              Yn <- L$layout[,2]
            }

            es <- as.data.frame(igraph::get.edgelist(G))

            if (nrow(es)==0) stop("Nothing to plot")

            edge_shapes <- list()
            for(i in 1:nrow(es)) {
              v0 <- es[i,]$V1
              v1 <- es[i,]$V2

              edge_shape = list(
                type = "line",
                opacity=0.25,
                line = list(color = "#030303", width = 0.3),
                x0 = Xn[v0],
                y0 = Yn[v0],
                x1 = Xn[v1],
                y1 = Yn[v1]
              )

              edge_shapes[[i]] <- edge_shape
            }


            network <- plotly::plot_ly(x = ~Xn, y = ~Yn,
                                       width = width,
                                       height = height,
                                       type="scatter",
                                       mode = "markers+text",
                                       fillcolor=x@doctype,
                                       hovertext = if (include_names==FALSE) {
                                         paste(x@lab, x@text, sep=":")
                                       } else {
                                         paste0(x@lab, ": ", x@text,
                                                if_else(is.na(x@drugnames), "", paste0(" [",x@drugnames,"]"))
                                         )
                                       },

                                       hoverinfo = "text"
            )

            axis <- list(title = "", showgrid = FALSE, showticklabels = FALSE, zeroline = FALSE)



            fig <- plotly::layout(
              autosize = F,
              network,
              shapes = edge_shapes,
              xaxis=axis,
              yaxis=axis,
              margin=list(
                l = 0,
                r = 0,
                b = 0,
                t = 0
              )
              #font=list(size=text_size)
            ) |>

              #        plotly::add_text(text=x@lab,
              #                 textfont = list(size = 8, textposition=2)
              #                 ) |>

              plotly::add_annotations(
                text=labvec,
                showarrow=leaf_label & stem_label,
                arrowsize=0.3,
                arrowwidth=0.1,
                ax=-10,
                ay=-10,
                font=list(size=text_size),
                #showarrow=FALSE,
                textangle=text_angle)
            # if wish to rotate the bottom nodes need to do this


            fig
          }
)

#################################
# same as nicetree
# can mostly remove but want to return nicetree2 class with @ATC and @whichlevs

setMethod("cutting",
          signature=c("nicetree2"),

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

            h2 <- new("nicetree2",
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



#############################
## constructor

### ' @importFrom visTAC make_ATC_df

nicetree2 <- function(whichlevs=c(2,3,5),
                      spanner=TRUE,
                      verbose=FALSE) {

  if (!identical(whichlevs, c(3,4,5)) & !identical(whichlevs, c(2,3,5))) stop("respecify levels for nicetree2")
  # TODO: nlev=3 so far but might want to allow e.g. 2:5

  # h <- visATC::atctree(schema="therapeutic")
  # dfh <- as(h, "data.frame")
  # abandoned in favour of following:

  dfh <- make_ATC_df(whichlevs=whichlevs)
  # should be able to access ATCdata which is included in sysdata.rdata in this package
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


  # transpose ATC levels  atctree to (1,2,3) for nicetree2:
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

  h2 <- new("nicetree2",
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
    if (verbose==TRUE)  print("Applying function to remove branches with no leaves (that is, no NICE documents)")
    h2 <- span(h2)
  }


  return(h2)

}

######################################################

setMethod("leaves", "nicetree2",
          function(h) {
            return(h@lab[h@lev==max(h@lev)])
          }

)

###################################

# return tree with all branches that don't terminate with leaves,
# or the complement : remove all branches that do
setMethod("span", "nicetree2",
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

            h2 <- new("nicetree2",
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
setMethod("parents", "nicetree2",
          function(h, nodes) {

            if (any(diff(nchar(nodes)))!=0) stop("nodes of different lengths specified")

            #   if (intree(h,node)==FALSE) stop("Specified node not in this tree")

            levlen <- c(1,3,4,5,7)[h@whichlevs] # lengths of labels in each level

            nodelev <- which(levlen==nchar(nodes[1])) # level of active node

            ret <- sapply(nodes, function(x) substr(x, 1, levlen[nodelev-1]))

            return(ret) #parent node
          })

##################################


setAs("nicetree2", "data.frame",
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

