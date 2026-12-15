data:extend({
  {
    type = "recipe-category",
    name = "py-monofuel-conversion"
  }
})

-- Clone Pyanodons Pressure Pump if available, otherwise fallback to assembling-machine-2
local base_entity = data.raw["assembling-machine"]["vacuum-pump-mk01"]
  or data.raw["assembling-machine"]["assembling-machine-2"]

local converter = table.deepcopy(base_entity)
converter.name = "py-monofuel-converter"
converter.type = "furnace"
converter.source_inventory_size = 0
converter.result_inventory_size = 0
converter.minable = { mining_time = 0.5, result = "py-monofuel-converter" }
converter.crafting_categories = { "py-monofuel-conversion" }

-- Clear assembling-machine-only and upgrade fields
converter.fixed_recipe = nil
converter.fixed_quality = nil
converter.fluid_boxes_off_when_no_fluid_recipe = nil
converter.ingredient_count = nil
converter.max_item_product_count = nil
converter.disabled_when_recipe_not_researched = nil
converter.next_upgrade = nil
converter.fast_replaceable_group = nil

-- Passive void energy source and baseline crafting speed
converter.energy_source = { type = "void" }
converter.energy_usage = "1W"
converter.crafting_speed = 1

-- Completely disable beacons, modules, and surface effects (Factorio 2.0+)
converter.allowed_effects = {}
converter.module_slots = 0
converter.effect_receiver = {
  uses_module_effects = false,
  uses_beacon_effects = false,
  uses_surface_effects = false
}

-- Resolve pipe connections from the cloned entity or build standard West/East ports
local input_connections = {
  { flow_direction = "input", direction = defines.direction.west, position = { -1, 0 } }
}
local output_connections = {
  { flow_direction = "output", direction = defines.direction.east, position = { 1, 0 } }
}

-- Ensure explicit flow directions for 2.1 unidirectional mixing prevention
for _, conn in ipairs(input_connections) do
  conn.flow_direction = "input"
end
for _, conn in ipairs(output_connections) do
  conn.flow_direction = "output"
end

-- Standard non-buffered fluid boxes (1000 volume accommodates 500-unit craft batch)
converter.fluid_boxes = {
  {
    production_type = "input",
    pipe_covers = pipecoverspictures(),
    volume = 1000,
    pipe_connections = input_connections
  },
  {
    production_type = "output",
    pipe_covers = pipecoverspictures(),
    volume = 1000,
    pipe_connections = output_connections
  }
}

-- Use PyPetroleumHandling subgroup if present
local target_subgroup = "production-machine"
if data.raw["item-subgroup"]["py-petroleum-handling-buildings"] then
  target_subgroup = "py-petroleum-handling-buildings"
elseif data.raw["item"]["pressure-pump"] and data.raw["item"]["pressure-pump"].subgroup then
  target_subgroup = data.raw["item"]["pressure-pump"].subgroup
end

data:extend({
  converter,
  {
    type = "item",
    name = "py-monofuel-converter",
    icon = converter.icon,
    icons = converter.icons,
    icon_size = converter.icon_size,
    subgroup = target_subgroup,
    order = "z[py-monofuel-converter]",
    place_result = "py-monofuel-converter",
    stack_size = 20
  },
  {
    type = "recipe",
    name = "py-monofuel-converter",
    enabled = true,
    ingredients = {
      { type = "item", name = "iron-plate", amount = 20 },
      { type = "item", name = "pipe", amount = 10 }
    },
    results = {
      { type = "item", name = "py-monofuel-converter", amount = 1 }
    }
  }
})
