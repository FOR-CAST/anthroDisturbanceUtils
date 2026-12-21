# repairGeometries() repairs invalid polygons in place, keeping rows and attributes

    Code
      out <- repairGeometries(x, "mining -- claims")
    Message
      The layer mining -- claims has invalid geometries: 1 of 1 repaired with terra::makeValid(); its total area is 0.0002 km2 before the repair and 0.00025 km2 after.
    Condition
      Warning:
      The repair of the layer mining -- claims changed the area of 1 feature(s) by more than 1%: check the layer as given.

# repairGeometries() keeps a line whose vertices coincide as given, in its row

    Code
      out <- repairGeometries(x, "roads")
    Message
      The layer roads has invalid geometries: 0 of 1 repaired with terra::makeValid(); 1 kept as given, as their repair would change their geometry type; its total length is 5 km before the repair and 5 km after.

# repairGeometries() repairs what it can and keeps the rest as given

    Code
      out <- repairGeometries(x, "forestry -- cutblocks")
    Message
      The layer forestry -- cutblocks has invalid geometries: 1 of 2 repaired with terra::makeValid(); 1 kept as given, as their repair would change their geometry type; its total area is 0.0001 km2 before the repair and 0.00015 km2 after.
    Condition
      Warning:
      The repair of the layer forestry -- cutblocks changed the area of 1 feature(s) by more than 1%: check the layer as given.

# repairGeometries() warns when a repair changes a feature's area by more than 1%

    Code
      out <- repairGeometries(x, "settlements")
    Message
      The layer settlements has invalid geometries: 1 of 1 repaired with terra::makeValid(); its total area is 0.00004 km2 before the repair and 0.0001 km2 after.
    Condition
      Warning:
      The repair of the layer settlements changed the area of 1 feature(s) by more than 1%: check the layer as given.

# repairGeometries() does not warn when a repair changes the area by 1% or less

    Code
      out <- repairGeometries(x, "settlements")
    Message
      The layer settlements has invalid geometries: 1 of 1 repaired with terra::makeValid(); its total area is 0.9999 km2 before the repair and 0.99992 km2 after.

# repairGeometries() names the layer only when given a name

    Code
      out <- repairGeometries(x)
    Message
      The layer has invalid geometries: 1 of 1 repaired with terra::makeValid(); its total area is 0.00004 km2 before the repair and 0.0001 km2 after.
    Condition
      Warning:
      The repair of the layer changed the area of 1 feature(s) by more than 1%: check the layer as given.

# repairGeometries() stops on arguments it cannot use

    Code
      repairGeometries(data.frame(x = 1))
    Condition
      Error:
      ! `x` must be a SpatVector.

---

    Code
      repairGeometries(square(0), layerName = c("a", "b"))
    Condition
      Error:
      ! `layerName` must be NULL or a character string.

