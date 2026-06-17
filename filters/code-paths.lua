local function is_path_like(text)
  return text:find('[/\\]') ~= nil and #text >= 24
end

local function latex_escape(text)
  local escaped = text
  escaped = escaped:gsub('\\', '\\textbackslash{}')
  escaped = escaped:gsub('([%%#&{}$])', '\\%1')
  return escaped
end

local function table_code_block(blocks)
  if not blocks then
    return nil
  end

  for _, block in ipairs(blocks) do
    if block.t == 'Plain' or block.t == 'Para' then
      for _, inline in ipairs(block.content) do
        if inline.t == 'Code' then
          return block
        end
      end
    end
  end

  return nil
end

local function rewrite_table_cell_code(blocks)
  local rewritten = false

  for _, block in ipairs(blocks) do
    if block.t == 'Plain' or block.t == 'Para' then
      for index, inline in ipairs(block.content) do
        if inline.t == 'Code' then
          block.content[index] = pandoc.RawInline(
            'latex',
            '\\mbox{}\\hspace{0pt}\\nolinkurl{' .. latex_escape(inline.text) .. '}'
          )
          rewritten = true
        end
      end
    end
  end

  if rewritten then
    return blocks
  end

  return nil
end

function Table(tbl)
  if FORMAT ~= 'latex' and FORMAT ~= 'beamer' then
    return nil
  end

  local changed = false

  local function rewrite_rows(rows)
    for _, row in ipairs(rows) do
      for _, cell in ipairs(row.cells) do
        if table_code_block(cell.contents) ~= nil then
          cell.contents = rewrite_table_cell_code(cell.contents) or cell.contents
          changed = true
        end
      end
    end
  end

  rewrite_rows(tbl.head.rows)
  for _, body in ipairs(tbl.bodies) do
    rewrite_rows(body.head)
    rewrite_rows(body.body)
  end
  rewrite_rows(tbl.foot.rows)

  if changed then
    return tbl
  end

  return nil
end

function Code(code)
  if FORMAT ~= 'latex' and FORMAT ~= 'beamer' then
    return nil
  end

  if not is_path_like(code.text) then
    return nil
  end

  return pandoc.RawInline('latex', '\\path{' .. code.text .. '}')
end
