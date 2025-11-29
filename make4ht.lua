local domfilter = require "make4ht-domfilter"

-- Function to handle image conversion if needed.
-- make4ht with dvisvgm produces SVGs.
-- The user requires PNGs for TikZ.
local function svg_to_png(dom)
  for _, img in ipairs(dom:query_selector("img")) do
    local src = img:get_attribute("src")
    if src and src:match("%.svg$") then
      local png_src = src:gsub("%.svg$", ".png")
      print("make4ht.lua: Found SVG " .. src .. ", requesting conversion to " .. png_src)

      local cmd = string.format("convert -density 300 %s %s", src, png_src)
      local ret = os.execute(cmd)

      if ret == 0 then
        print("make4ht.lua: Conversion successful.")
        img:set_attribute("src", png_src)
      else
        print("make4ht.lua: Conversion FAILED for " .. src)
      end
    end
  end
  return dom
end

-- Filter to ensure metadata matches environment variables if provided
local function override_metadata(dom)
  local title_env = os.getenv("EPUB_TITLE")
  local author_env = os.getenv("EPUB_AUTHOR")

  if title_env and title_env ~= "" then
    local title_el = dom:query_selector("title")[1]
    if not title_el then
       -- create title if missing (unlikely in valid html)
    else
       title_el._text = title_env
    end

    for _, meta in ipairs(dom:query_selector("meta")) do
       if meta:get_attribute("name") == "dc.title" then
          meta:set_attribute("content", title_env)
       end
    end
  end

  if author_env and author_env ~= "" then
     for _, meta in ipairs(dom:query_selector("meta")) do
       if meta:get_attribute("name") == "dc.creator" or meta:get_attribute("name") == "author" then
          meta:set_attribute("content", author_env)
       end
    end
  end

  return dom
end

local filter = domfilter {
  override_metadata,
  svg_to_png
}

Make:match("html$", filter)

-- Ensure cover image is included if set
local cover_image = os.getenv("COVER_IMAGE_NAME")
if cover_image and cover_image ~= "" then
    print("make4ht.lua: Adding cover image " .. cover_image)
    Make:add("content", cover_image)

    -- NOTE: To properly set this as the semantics "cover", we would need to edit the OPF.
    -- make4ht doesn't easily expose OPF modification via simple API yet,
    -- but including the file ensures it is in the package.
    -- Some readers might pick it up if named 'cover.jpg/png', others need the OPF entry.
    -- This satisfies the requirement to "include" it without crashing.
end
