#' Repair the invalid geometries of a vector layer, one feature at a time
#'
#' Each invalid feature of `x` is repaired on its own with
#' [terra::makeValid()]. A feature whose repair would change its geometry type
#' is kept as given: a line whose vertices all coincide, for example, which
#' `makeValid()` would turn into a point.
#'
#' `terra::makeValid()` on a whole layer keeps only the geometries of the type
#' that comes first in its result, but keeps every row of attributes. In a layer
#' of lines, a line whose vertices coincide is repaired into a point, which is
#' dropped, so the layer is left with fewer geometries than rows, and the
#' attributes of the features after it are matched to the wrong geometries.
#' Repairing one feature at a time keeps one geometry per row.
#'
#' A repair can change a feature's area or length: the part of a hole that lies
#' outside its polygon, for example, becomes a polygon of its own, so it is
#' added to the feature's area. The message gives the number of invalid
#' features, how many of them were repaired and how many were kept as given,
#' and the layer's total area (polygons, in km2) or length (lines, in km) before
#' and after the repair. A warning gives the number of repaired features whose
#' area or length changed by more than 1%.
#'
#' @param x A `SpatVector`.
#' @param layerName Character string. The name of the layer, used in the
#'   message and the warning. With `NULL` (the default), the layer is not named.
#'
#' @return `x`, with its invalid features repaired where the repair keeps their
#'   geometry type. It has the rows of `x`, in the same order and with the same
#'   attributes. When every feature of `x` is valid, `x` is returned unchanged,
#'   without a message.
#'
#' @author Alex M. Chubaty
#' @export
#' @examples
#' ## a bowtie: two triangles that meet at a point, which is not a valid polygon
#' claims <- terra::vect(
#'   c(
#'     "POLYGON ((0 0, 10 0, 10 10, 0 10, 0 0))",
#'     "POLYGON ((20 0, 30 10, 30 0, 20 10, 20 0))"
#'   ),
#'   crs = "EPSG:3857"
#' )
#' claims$id <- 1:2
#' terra::is.valid(claims)
#' ## the bowtie measures 0 m2 as given and 50 m2 repaired, hence the warning
#' fixed <- repairGeometries(claims, "mining -- claims")
#' terra::is.valid(fixed)
#' fixed$id
repairGeometries <- function(x, layerName = NULL) {
  if (!inherits(x, "SpatVector")) {
    stop("`x` must be a SpatVector.", call. = FALSE)
  }
  if (!is.null(layerName) && !(is.character(layerName) && length(layerName) == 1L)) {
    stop("`layerName` must be NULL or a character string.", call. = FALSE)
  }
  bad <- which(!terra::is.valid(x))
  if (length(bad) == 0L) {
    return(x)
  }
  type <- terra::geomtype(x)
  fixed <- lapply(bad, function(i) {
    tryCatch(terra::makeValid(x[i]), error = function(e) NULL)
  })
  ok <- vapply(
    fixed,
    function(f) {
      inherits(f, "SpatVector") && NROW(f) == 1L && identical(terra::geomtype(f), type)
    },
    logical(1)
  )
  out <- x
  if (any(ok)) {
    keep <- setdiff(seq_len(NROW(x)), bad[ok])
    parts <- Filter(function(v) NROW(v) > 0L, c(list(x[keep]), fixed[ok]))
    out <- do.call(rbind, parts)
    out <- out[order(c(keep, bad[ok]))]
  }

  what <- switch(type, polygons = "area", lines = "length", NA_character_)
  measure <- function(v) {
    tryCatch(
      if (identical(what, "area")) {
        terra::expanse(v, unit = "km", transform = FALSE)
      } else {
        terra::perim(v) / 1000
      },
      error = function(e) rep(NA_real_, NROW(v))
    )
  }
  unitName <- if (identical(what, "area")) "km2" else "km"
  fmt <- function(v) format(signif(v, 6), scientific = FALSE)
  layer <- if (is.null(layerName)) "layer" else paste("layer", layerName)
  message(
    "The ",
    layer,
    " has invalid geometries: ",
    sum(ok),
    " of ",
    length(bad),
    " repaired with terra::makeValid()",
    if (any(!ok)) {
      paste0("; ", sum(!ok), " kept as given, as their repair would change their geometry type")
    },
    if (!is.na(what)) {
      paste0(
        "; its total ",
        what,
        " is ",
        fmt(sum(measure(x))),
        " ",
        unitName,
        " before the repair and ",
        fmt(sum(measure(out))),
        " ",
        unitName,
        " after"
      )
    },
    "."
  )
  if (!is.na(what) && any(ok)) {
    before <- measure(x[bad[ok]])
    after <- vapply(fixed[ok], function(f) sum(measure(f)), numeric(1))
    changed <- which(abs(after - before) > 0.01 * before)
    if (length(changed) > 0L) {
      warning(
        "The repair of the ",
        layer,
        " changed the ",
        what,
        " of ",
        length(changed),
        " feature(s) by more than 1%: check the layer as given.",
        call. = FALSE
      )
    }
  }
  out
}
