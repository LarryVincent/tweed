-- Cover image and footer from front matter, so a report needs no partial files.
--
--   cover-image: images/cover.jpg        # full-width image above the title
--   cover-alt: "Describe the image"      # alt text (required with cover-image)
--   footer: "© 2026 Your Name | [Terms](#terms-of-use)"   # markdown
--
-- Leave a key out and that piece is left out. Styles live in tweed.scss
-- (.report-hero and .tweed-footer).

local function str(x)
  return x and pandoc.utils.stringify(x) or nil
end

local function attr_escape(s)
  return (s:gsub("&", "&amp;"):gsub('"', "&quot;"):gsub("'", "&#39;"):gsub("<", "&lt;"))
end

function Meta(meta)
  if not quarto.doc.is_format("html") then return end

  local image = str(meta["cover-image"])
  if image and image ~= "" then
    local alt = str(meta["cover-alt"])
    if not alt or alt == "" then
      error("Tweed: `cover-image` is set but `cover-alt` is missing. Describe the cover image in `cover-alt`.")
    end
    quarto.doc.include_text("before-body", string.format(
      '<div class="report-hero" style="background-image: url(\'%s\');" role="img" aria-label="%s"></div>',
      attr_escape(image), attr_escape(alt)
    ))
  end

  local footer = meta["footer"]
  if footer then
    local blocks = pandoc.utils.type(footer) == "Inlines"
      and pandoc.Blocks({ pandoc.Plain(footer) })
      or pandoc.Blocks(footer)
    local html = pandoc.write(pandoc.Pandoc(blocks), "html")
    quarto.doc.include_text("after-body",
      '<footer class="tweed-footer">\n' .. html .. '\n</footer>')
  end
end
