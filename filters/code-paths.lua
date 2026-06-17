local function is_path_like(text)
  return text:find('[/\\]') ~= nil and #text >= 24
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
