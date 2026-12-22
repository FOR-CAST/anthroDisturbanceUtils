test_that("repairGeometries() repairs invalid polygons in place, keeping rows and attributes", {
  ## a bowtie between two squares: its two triangles meet at (25 5), so it is invalid
  x <- terra::vect(
    c(
      "POLYGON ((0 0, 10 0, 10 10, 0 10, 0 0))",
      "POLYGON ((20 0, 30 10, 30 0, 20 10, 20 0))",
      "POLYGON ((40 0, 50 0, 50 10, 40 10, 40 0))"
    ),
    crs = "EPSG:3857"
  )
  x$id <- 1:3
  expect_snapshot(out <- repairGeometries(x, "mining -- claims"))
  expect_identical(terra::is.valid(out), rep(TRUE, 3))
  expect_identical(out$id, 1:3)
  expect_identical(terra::geom(out[c(1, 3)]), terra::geom(x[c(1, 3)]))
  expect_equal(terra::expanse(out[2], transform = FALSE), 50)
})

test_that("repairGeometries() keeps a line whose vertices coincide as given, in its row", {
  ## the second road is a single point drawn as a line: makeValid() would make it a point
  x <- terra::vect(
    c(
      "LINESTRING (0 0, 4000 0)",
      "LINESTRING (2000 2000, 2000 2000)",
      "LINESTRING (0 1000, 1000 1000)"
    ),
    crs = "EPSG:3857"
  )
  x$name <- c("road", "stub", "trail")
  expect_snapshot(out <- repairGeometries(x, "roads"))
  expect_equal(nrow(as.data.frame(out, geom = "WKT")), 3)
  expect_identical(out$name, x$name)
  expect_identical(terra::geom(out), terra::geom(x))
})

test_that("repairGeometries() repairs what it can and keeps the rest as given", {
  ## the first polygon has no area: makeValid() would make it a line
  x <- terra::vect(
    c(
      "POLYGON ((0 0, 10 0, 20 0, 0 0))",
      "POLYGON ((20 0, 30 10, 30 0, 20 10, 20 0))",
      "POLYGON ((40 0, 50 0, 50 10, 40 10, 40 0))"
    ),
    crs = "EPSG:3857"
  )
  x$id <- 1:3
  expect_snapshot(out <- repairGeometries(x, "forestry -- cutblocks"))
  expect_identical(terra::is.valid(out), c(FALSE, TRUE, TRUE))
  expect_identical(out$id, 1:3)
  expect_identical(terra::geom(out[c(1, 3)]), terra::geom(x[c(1, 3)]))
})

test_that("repairGeometries() warns when a repair changes a feature's area by more than 1%", {
  ## a 100 m2 square with a 60 m2 hole reaching half outside it: 40 m2 as given, 100 m2 repaired
  x <- terra::vect(
    "POLYGON ((0 0, 10 0, 10 10, 0 10, 0 0), (5 2, 15 2, 15 8, 5 8, 5 2))",
    crs = "EPSG:3857"
  )
  expect_snapshot(out <- repairGeometries(x, "settlements"))
  expect_equal(terra::expanse(out, transform = FALSE), 100)
})

test_that("repairGeometries() does not warn when a repair changes the area by 1% or less", {
  ## a 1 km2 square with a 100 m2 hole reaching 1 m outside it: 999900 m2 as given, 999920 repaired
  x <- terra::vect(
    paste0(
      "POLYGON ((0 0, 1000 0, 1000 1000, 0 1000, 0 0), ",
      "(991 500, 1001 500, 1001 510, 991 510, 991 500))"
    ),
    crs = "EPSG:3857"
  )
  expect_snapshot(out <- repairGeometries(x, "settlements"))
  expect_no_warning(suppressMessages(repairGeometries(x, "settlements")))
  expect_equal(terra::expanse(out, transform = FALSE), 999920)
})

test_that("repairGeometries() names the layer only when given a name", {
  x <- terra::vect(
    "POLYGON ((0 0, 10 0, 10 10, 0 10, 0 0), (5 2, 15 2, 15 8, 5 8, 5 2))",
    crs = "EPSG:3857"
  )
  expect_snapshot(out <- repairGeometries(x))
})

test_that("repairGeometries() returns a valid or empty layer unchanged, without a message", {
  x <- square(0)
  expect_no_message(out <- repairGeometries(x, "valid"))
  expect_identical(out, x)
  expect_no_message(out <- repairGeometries(x[0], "empty"))
  expect_equal(nrow(out), 0)
})

test_that("repairGeometries() stops on arguments it cannot use", {
  expect_snapshot(repairGeometries(data.frame(x = 1)), error = TRUE)
  expect_snapshot(repairGeometries(square(0), layerName = c("a", "b")), error = TRUE)
})
