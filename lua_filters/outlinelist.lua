-- ~/.config/nvim/lua_filters/outlinelist.lua
function OrderedList(elem)
   elem.style = "DefaultStyle"
   elem.delimiter = "DefaultDelim"
   return elem
end
-- -- ~/.config/nvim/lua_filters/outlinelist.lua
--
-- -- Pass 1: Clean attributes on ALL ordered lists so Pandoc omits \def\labelenum
-- local clean_lists = {
--    OrderedList = function(elem)
--       elem.style = "DefaultStyle"
--       elem.delimiter = "DefaultDelim"
--       return elem
--    end,
-- }
--
-- -- Pass 2: Wrap ONLY root-level lists sitting at the top of the document
-- local wrap_top_level = {
--    Pandoc = function(doc)
--       local new_blocks = {}
--       for _, block in ipairs(doc.blocks) do
--          if block.t == "OrderedList" then
--             table.insert(new_blocks, pandoc.RawBlock("latex", "\\begin{outlinelist}"))
--             table.insert(new_blocks, block)
--             table.insert(new_blocks, pandoc.RawBlock("latex", "\\end{outlinelist}"))
--          else
--             table.insert(new_blocks, block)
--          end
--       end
--       return pandoc.Pandoc(new_blocks, doc.meta)
--    end,
-- }
--
-- -- Return both passes in exact execution order
-- return {
--    clean_lists,
--    wrap_top_level,
-- }
