-- Parse Factorio energy strings ("2MJ", "500kJ", "1.5GJ", etc.) into Joules
local function parse_energy_joules(energy_str)
  if not energy_str or type(energy_str) ~= "string" then
    return nil
  end
  local num, unit = energy_str:match("^([%d%.]+[eE]?[%+%-]?%d*)%s*([a-zA-Z]+)$")
  num = tonumber(num)
  if not num then return nil end

  local multipliers = {
    j  = 1,
    kj = 1e3,
    mj = 1e6,
    gj = 1e9,
    tj = 1e12,
    pj = 1e15,
    ej = 1e18,
    zj = 1e21,
    yj = 1e24
  }
  local mult = multipliers[unit:lower()]
  if not mult then return nil end

  return num * mult
end

-- Resolve target fluid (fuel-oil from PyPetroleumHandling, fallback to heavy-oil)
local target_fluid_name = "fuel-oil"
local target_fluid = data.raw.fluid[target_fluid_name]

if not target_fluid then
  target_fluid_name = "heavy-oil"
  target_fluid = data.raw.fluid[target_fluid_name]
end

if not target_fluid or not target_fluid.fuel_value then
  log("[py-monofuel-converter] No valid target fluid with fuel_value found, skipping conversion recipe generation.")
  return
end

local target_joules = parse_energy_joules(target_fluid.fuel_value)
if not target_joules or target_joules <= 0 then
  log("[py-monofuel-converter] Target fluid " .. target_fluid_name .. " has invalid fuel_value: " .. tostring(target_fluid.fuel_value))
  return
end

-- Resolve subgroup matching data.lua
local target_subgroup = "production-machine"
if data.raw["item-subgroup"]["py-petroleum-handling-buildings"] then
  target_subgroup = "py-petroleum-handling-buildings"
elseif data.raw["item"]["pressure-pump"] and data.raw["item"]["pressure-pump"].subgroup then
  target_subgroup = data.raw["item"]["pressure-pump"].subgroup
end

-- Parameters for 10,000 fluid/sec throughput:
-- 500 units consumed every 0.05 seconds (3 ticks at crafting_speed 1) = 10,000 units/second
local input_amount = 500
local energy_required = 0.05

local new_recipes = {}

for fluid_name, fluid in pairs(data.raw.fluid) do
  if fluid_name ~= target_fluid_name and not fluid.parameter and fluid.fuel_value then
    local input_joules = parse_energy_joules(fluid.fuel_value)
    if input_joules and input_joules > 0 then
      local output_amount = input_amount * (input_joules / target_joules)

      -- Only generate if output amount is above Factorio's minimum fluid epsilon (1e-5)
      if output_amount >= 1e-5 then
        local recipe = {
          type = "recipe",
          name = "py-convert-" .. fluid_name .. "-to-" .. target_fluid_name,
          categories = { "py-monofuel-conversion" },
          subgroup = target_subgroup,
          order = "a[" .. fluid_name .. "]",
          enabled = true,
          hidden = true,
          hide_from_player_crafting = true,
          auto_recycle = false,
          energy_required = energy_required,
          ingredients = {
            { type = "fluid", name = fluid_name, amount = input_amount }
          },
          results = {
            { type = "fluid", name = target_fluid_name, amount = output_amount }
          },
          main_product = target_fluid_name,
          localised_name = {
            "recipe-name.py-convert-fluid",
            { "fluid-name." .. fluid_name },
            { "fluid-name." .. target_fluid_name }
          }
        }

        if fluid.icons then
          recipe.icons = table.deepcopy(fluid.icons)
        elseif fluid.icon then
          recipe.icon = fluid.icon
          recipe.icon_size = fluid.icon_size or 64
        end

        table.insert(new_recipes, recipe)
      end
    end
  end
end

if #new_recipes > 0 then
  data:extend(new_recipes)
end
