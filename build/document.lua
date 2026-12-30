-- Extract the source title for the standalone document header and promote
-- subsequent headings so the original document hierarchy remains intact.
local repo = 'https://github.com/RealBorg/AI-Manifest/blob/main/'
local companions = {
  ['README.md'] = 'manifesto.html',
  ['EXECUTIVE-SUMMARY.md'] = 'executive-summary.html',
  ['DECLARATION.md'] = 'declaration.html',
  ['EXECUTIVE-SUMMARY.ar.md'] = 'executive-summary-ar.html',
  ['DECLARATION.ar.md'] = 'declaration-ar.html'
}

function Pandoc(doc)
  local blocks = doc.blocks
  if blocks[1] and blocks[1].t == 'Header' then
    doc.meta.title = pandoc.MetaInlines(blocks[1].content)
    table.remove(blocks, 1)
    if blocks[1] and blocks[1].t == 'Header' and blocks[1].level == 2 then
      doc.meta.subtitle = pandoc.MetaInlines(blocks[1].content)
      table.remove(blocks, 1)
    end
    if blocks[1] and blocks[1].t == 'Para' and #blocks[1].content == 1 and blocks[1].content[1].t == 'Emph' then
      local description = blocks[1].content[1].content
      if not doc.meta.subtitle then
        doc.meta.subtitle = pandoc.MetaInlines(description)
        table.remove(blocks, 1)
      end
    end
    -- Keep the publication date in the document header instead of after the TOC.
    for i = 1, math.min(2, #blocks) do
      local block = blocks[i]
      if block.t == 'Para' and (pandoc.utils.stringify(block) == 'December 2026' or pandoc.utils.stringify(block) == 'ديسمبر 2026') then
        doc.meta.date = pandoc.MetaString(pandoc.utils.stringify(block))
        table.remove(blocks, i)
        break
      end
    end
    for _, block in ipairs(blocks) do
      if block.t == 'Header' then
        block.level = math.max(1, block.level - 1)
      end
    end
  end
  return doc:walk({ Table = function(tbl)
    -- GFM does not specify column widths. Give prose tables explicit widths
    -- in LaTeX so their cells wrap rather than running off the page.
    if FORMAT == 'latex' then
      local widths = ({ [2] = {0.26, 0.74}, [3] = {0.24, 0.36, 0.40} })[#tbl.colspecs]
      if widths then
        local specs = tbl.colspecs
        for i, width in ipairs(widths) do specs[i] = {specs[i][1], width} end
        tbl.colspecs = specs
      end
    end
    return tbl
  end, Link = function(link)
    local target = link.target
    if target:match('^[%w+.-]+:') or target:match('^#') then return link end
    if FORMAT:match('html') then
      link.target = companions[target] or (target:match('^dist/') and target:sub(6)) or (repo .. target)
    else
      link.target = repo .. target
    end
    return link
  end })
end
