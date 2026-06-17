local fallback_symbols = {
  [0x00B1] = true, -- plus-minus
  [0x00D7] = true, -- multiplication sign
  [0x00F7] = true  -- division sign
}

local ranges = {
  {0x2190, 0x21FF},   -- Arrows
  {0x2200, 0x22FF},   -- Mathematical Operators
  {0x27C0, 0x27EF},   -- Miscellaneous Mathematical Symbols-A
  {0x2980, 0x29FF},   -- Miscellaneous Mathematical Symbols-B
  {0x2A00, 0x2AFF},   -- Supplemental Mathematical Operators
  {0x1D400, 0x1D7FF}  -- Mathematical Alphanumeric Symbols
}

local function is_ascii_radical_operand(char)
  return char ~= nil and char.text:match('^[A-Za-z0-9]$') ~= nil
end

local RADICAL_HEIGHT_GUARD = 'x+1'

local function radical_height_guard()
  return '\\vphantom{' .. RADICAL_HEIGHT_GUARD .. '}'
end

local function sqrt_single_char(operand)
  -- The radical height guard forces the taller radical variant used by
  -- multi-character roots; otherwise \sqrt{x} and \sqrt{2} can look sunken.
  return '\\sqrt{' .. radical_height_guard() .. operand .. '}'
end

local function sqrt_standalone()
  -- Use a real radical with the same radical height guard instead of \surd.
  return '\\sqrt{' .. radical_height_guard() .. '}'
end

local overrides = {
  -- Keep this table small. Prefer Unicode math glyphs via unicode-math;
  -- use overrides only for symbols that need a more compatible LaTeX form.
  [0x221A] = '\\ensuremath{' .. sqrt_standalone() .. '}' -- standalone square root
}

local function is_math_symbol(codepoint)
  if fallback_symbols[codepoint] then
    return true
  end

  for _, range in ipairs(ranges) do
    if codepoint >= range[1] and codepoint <= range[2] then
      return true
    end
  end

  return false
end

local function utf8_chars(text)
  local chars = {}
  for position, codepoint in utf8.codes(text) do
    local next_position = utf8.offset(text, 2, position) or (#text + 1)
    table.insert(chars, {
      text = text:sub(position, next_position - 1),
      codepoint = codepoint
    })
  end
  return chars
end

function Str(str)
  if FORMAT ~= 'latex' and FORMAT ~= 'beamer' then
    return nil
  end

  local result = {}
  local buffer = {}
  local changed = false

  local function flush_buffer()
    if #buffer > 0 then
      table.insert(result, pandoc.Str(table.concat(buffer)))
      buffer = {}
    end
  end

  local chars = utf8_chars(str.text)
  local i = 1
  while i <= #chars do
    local char = chars[i]
    if is_math_symbol(char.codepoint) then
      changed = true
      flush_buffer()
      local replacement
      if char.codepoint == 0x221A and is_ascii_radical_operand(chars[i + 1]) then
        replacement = '\\ensuremath{' .. sqrt_single_char(chars[i + 1].text) .. '}'
        i = i + 1
      else
        replacement = overrides[char.codepoint] or ('\\ensuremath{' .. char.text .. '}')
      end
      table.insert(result, pandoc.RawInline('latex', replacement))
    else
      table.insert(buffer, char.text)
    end
    i = i + 1
  end

  if not changed then
    return nil
  end

  flush_buffer()
  return result
end

function Math(math)
  if FORMAT ~= 'latex' and FORMAT ~= 'beamer' then
    return nil
  end

  local text = math.text
  if not text:find('√', 1, true) then
    return nil
  end

  text = text:gsub('√%s*(%b{})', '\\sqrt%1')
  text = text:gsub('√%s*([A-Za-z0-9])', function(operand)
    return sqrt_single_char(operand)
  end)
  text = text:gsub('√', '\\mathord{' .. sqrt_standalone() .. '}')

  math.text = text
  return math
end
