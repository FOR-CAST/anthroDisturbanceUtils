# Repair the invalid geometries of a vector layer, one feature at a time

Each invalid feature of `x` is repaired on its own with
[`terra::makeValid()`](https://rspatial.github.io/terra/reference/is.valid.html).
A feature whose repair would change its geometry type is kept as given:
a line whose vertices all coincide, for example, which `makeValid()`
would turn into a point.

## Usage

``` r
repairGeometries(x, layerName = NULL)
```

## Arguments

- x:

  A `SpatVector`.

- layerName:

  Character string. The name of the layer, used in the message and the
  warning. With `NULL` (the default), the layer is not named.

## Value

`x`, with its invalid features repaired where the repair keeps their
geometry type. It has the rows of `x`, in the same order and with the
same attributes. When every feature of `x` is valid, `x` is returned
unchanged, without a message.

## Details

[`terra::makeValid()`](https://rspatial.github.io/terra/reference/is.valid.html)
on a whole layer keeps only the geometries of the type that comes first
in its result, but keeps every row of attributes. In a layer of lines, a
line whose vertices coincide is repaired into a point, which is dropped,
so the layer is left with fewer geometries than rows, and the attributes
of the features after it are matched to the wrong geometries. Repairing
one feature at a time keeps one geometry per row.

A repair can change a feature's area or length: the part of a hole that
lies outside its polygon, for example, becomes a polygon of its own, so
it is added to the feature's area. The message gives the number of
invalid features, how many of them were repaired and how many were kept
as given, and the layer's total area (polygons, in km2) or length
(lines, in km) before and after the repair. A warning gives the number
of repaired features whose area or length changed by more than 1%.

## Author

Alex M. Chubaty

## Examples

``` r
## a bowtie: two triangles that meet at a point, which is not a valid polygon
claims <- terra::vect(
  c(
    "POLYGON ((0 0, 10 0, 10 10, 0 10, 0 0))",
    "POLYGON ((20 0, 30 10, 30 0, 20 10, 20 0))"
  ),
  crs = "EPSG:3857"
)
claims$id <- 1:2
terra::is.valid(claims)
#> [1]  TRUE FALSE
## the bowtie measures 0 m2 as given and 50 m2 repaired, hence the warning
fixed <- repairGeometries(claims, "mining -- claims")
#> The layer mining -- claims has invalid geometries: 1 of 1 repaired with terra::makeValid(); its total area is 0.0001 km2 before the repair and 0.00015 km2 after.
#> Warning: The repair of the layer mining -- claims changed the area of 1 feature(s) by more than 1%: check the layer as given.
terra::is.valid(fixed)
#> [1] TRUE TRUE
fixed$id
#> [1] 1 2
```
