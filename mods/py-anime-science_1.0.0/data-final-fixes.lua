local science_replacements = {
  -- Vanilla science packs
  ["automation-science-pack"] = "__py-anime-science__/graphics/icons/chibiEris.png",
  ["logistic-science-pack"]   = "__py-anime-science__/graphics/icons/nemuScience.png",
  ["military-science-pack"]   = "__py-anime-science__/graphics/icons/chibiRemi.png",
  ["chemical-science-pack"]   = "__py-anime-science__/graphics/icons/chibiRem.png",
  ["production-science-pack"] = "__py-anime-science__/graphics/icons/makiScience.png",
  ["utility-science-pack"]    = "__py-anime-science__/graphics/icons/mikuruScience.png",
  ["space-science-pack"]      = "__py-anime-science__/graphics/icons/arimaScience.png",

  -- Standard Pyanodon science packs
  ["py-science-pack-1"]       = "__py-anime-science__/graphics/icons/futabaScience.png",
  ["py-science-pack-2"]       = "__py-anime-science__/graphics/icons/myneScience.png",
  ["py-science-pack-3"]       = "__py-anime-science__/graphics/icons/nowaScience.png",
  ["py-science-pack-4"]       = "__py-anime-science__/graphics/icons/chibiKaoruko.png"
}

for item_name, new_icon in pairs(science_replacements) do
  -- In Factorio 2.0+, the 'tool' prototype was removed. Science packs are 'item'.
  local proto = data.raw.item[item_name]
  if proto then
    proto.icon = new_icon
    proto.icon_size = 128
    proto.icons = nil -- Clears any layered icon definitions
  end
end