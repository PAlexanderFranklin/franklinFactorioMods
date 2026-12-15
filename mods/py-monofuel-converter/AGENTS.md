# AGENTS.md — Pyanodons Monofuel Converter (`py-monofuel-converter`)

## Purpose & Design Context
This Factorio 2.1+ mod eliminates repetitive multi-fluid fuel manifolds ("sushi pipes") and brittle cross-factory coupling in Pyanodons by standardizing any combustible fluid into a single unified liquid fuel (**Fuel Oil**, `fuel-oil`) at **100% energy efficiency**.

In vanilla Pyanodons, routing chemical byproducts (such as Carbolic Oil, Tar, Naphtha, or Syngas) directly into critical production lines (e.g., Duralumin smelting) risks stalling essential metals whenever upstream byproduct consumers are reconfigured. This mod provides a dedicated converter building that normalizes any combustible fluid into Fuel Oil without breaking energy balance or allowing productivity/speed exploits.

---

## Current Architecture (Fluid-Per-Second Furnace Implementation)

### File Structure
* `info.json` — Mod metadata targeting Factorio `2.1` with optional dependencies on `? pypetroleumhandling`, `? pyalienlife`, `? pyalternativeenergy`, and `? pypostprocessing` to ensure proper load order.
* `data.lua` — Defines the `py-monofuel-conversion` recipe category and the `py-monofuel-converter` furnace entity/item/recipe.
* `data-final-fixes.lua` — Dynamically inspects all combustible fluids in `data.raw.fluid` and generates per-fluid conversion recipes into `fuel-oil` (fallback `heavy-oil`) using Factorio 2.1's `categories` table.
* `locale/en/locale.cfg` — English localization strings.

### Entity & Mechanics (`py-monofuel-converter`)
* **Visuals & Footprint:** Deep-cloned from Pyanodons' `pressure-pump` (`assembling-machine` or `furnace` prototype, falling back to `assembling-machine-2` if standalone), preserving its sprite sheet and input/output pipe geometry.
* **Prototype Type (`furnace`):**
  * Configured as `type = "furnace"` with `source_inventory_size = 0` and `result_inventory_size = 0`.
  * Furnaces automatically select the matching conversion recipe based on whichever fluid is present in the input fluidbox, eliminating manual recipe setting or circuit controls.
* **Energy & Throughput Model:**
  * Passive void energy source: `energy_source = { type = "void" }`, `energy_usage = "1W"`.
  * `crafting_speed = 1`.
  * Target throughput: **10,000 fluid/sec** (500 units consumed every `0.05s` / 3 ticks).
* **Fluid Boxes (Factorio 2.1 Standards):**
  * Both input and output use standard non-buffered fluidboxes (`volume = 1000`).
  * Explicit unidirectional flow: `flow_direction = "input"` on input connections and `flow_direction = "output"` on output connections, preventing 2.1 bidirectional fluid-mixing blocks.
* **100% Dynamic Energy Balance (`data-final-fixes.lua`):**
  * Parses energy strings using an SI-prefix-aware parser (`J` through `YJ`, scientific notation).
  * Computes `output_amount = 500 * (input_joules / target_joules)`.
  * Skips fluids whose output amount is below Factorio's epsilon threshold (`1e-5`).
* **Factorio 2.1 Recipe Compatibility:**
  * Uses `categories = { "py-monofuel-conversion" }` (replaces deprecated `category` / `additional_categories`).
  * Sets `auto_recycle = false` and `main_product = target_fluid_name`.
* **Exploit & Buff Immunity:**
  * `allowed_effects = {}`, `module_slots = 0`, and `effect_receiver = { uses_module_effects = false, uses_beacon_effects = false, uses_surface_effects = false }` prevent beacons, modules, or surface modifiers from altering throughput or creating free energy.

---

## Coding & Modification Conventions
* **Preserve Energy Conservation:** Any changes to recipe time, crafting speed, or batch sizes must keep `energy_in == energy_out` dynamically computed in `data-final-fixes.lua`—never hardcode Pyanodons `fuel_value` constants.
* **Keep Beacon/Module Lockout:** Maintain `allowed_effects = {}` and `effect_receiver` flags disabled on the converter entity.
* **Maintain Pyanodons Compatibility:** Keep `? pypetroleumhandling` optional in `info.json` and preserve fallback lookups (`heavy-oil`, `assembling-machine-2`) so the mod loads cleanly both inside a full Pyanodons suite and in isolated test environments.
