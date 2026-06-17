local system = require 'pandoc.system'
local path = require 'pandoc.path'

local options = {
  format = 'pdf',
  theme = 'default',
  background = 'transparent',
  scale = '1',
  output_dir = '.pandoc-mermaid-cache',
  command = nil
}

local mermaid_command = nil

local function stringify_meta(meta, key, fallback)
  if meta[key] == nil then
    return fallback
  end
  return pandoc.utils.stringify(meta[key])
end

local function simple_hash(text)
  local h1 = 5381
  local h2 = 52711
  for i = 1, #text do
    local b = string.byte(text, i)
    h1 = (h1 * 33 + b) % 4294967296
    h2 = (h2 * 131 + b) % 4294967296
  end
  return string.format('%08x%08x', h1, h2)
end

local function has_class(classes, class)
  for _, value in ipairs(classes) do
    if value == class then
      return true
    end
  end
  return false
end

local function split_search_path(value)
  local parts = {}
  if value == nil or value == '' then
    return parts
  end

  local separator = package.config:sub(1, 1) == '\\' and ';' or ':'
  local pattern = '([^' .. separator .. ']+)'
  for item in string.gmatch(value, pattern) do
    table.insert(parts, item)
  end
  return parts
end

local function candidate_names()
  if package.config:sub(1, 1) == '\\' then
    return {'mmdc.cmd', 'mmdc.exe', 'mmdc'}
  end
  return {'mmdc'}
end

local function find_mermaid_cli()
  if options.command ~= nil and options.command ~= '' then
    return options.command
  end

  local env = system.environment()
  local search = env.PATH or env.Path or ''
  for _, dir in ipairs(split_search_path(search)) do
    for _, name in ipairs(candidate_names()) do
      local candidate = path.join({dir, name})
      if path.exists(candidate) then
        return candidate
      end
    end
  end

  return nil
end

local function ensure_mermaid_cli()
  if mermaid_command ~= nil then
    return mermaid_command
  end

  mermaid_command = find_mermaid_cli()
  if mermaid_command == nil then
    error('Mermaid CLI was not found. Install it with: npm install -g @mermaid-js/mermaid-cli')
  end
  system.command(mermaid_command, {'--version'})
  return mermaid_command
end

local function ensure_directory(dir)
  if not path.exists(dir) then
    system.make_directory(dir, true)
  end
end

local function render_mermaid(source, caption_text)
  local command = ensure_mermaid_cli()
  ensure_directory(options.output_dir)

  local key = simple_hash(table.concat({
    source,
    options.format,
    options.theme,
    options.background,
    options.scale
  }, '\n'))

  local input = path.join({options.output_dir, key .. '.mmd'})
  local output = path.join({options.output_dir, key .. '.' .. options.format})

  if not path.exists(output) then
    system.write_file(input, source)
    system.command(command, {
      '-i', input,
      '-o', output,
      '-t', options.theme,
      '-b', options.background,
      '-s', options.scale
    })
  end

  return pandoc.Para({
    pandoc.Image(caption_text, output)
  })
end

function Meta(meta)
  options.format = stringify_meta(meta, 'mermaid-format', options.format)
  options.theme = stringify_meta(meta, 'mermaid-theme', options.theme)
  options.background = stringify_meta(meta, 'mermaid-background', options.background)
  options.scale = stringify_meta(meta, 'mermaid-scale', options.scale)
  options.output_dir = stringify_meta(meta, 'mermaid-output-dir', options.output_dir)
  options.command = stringify_meta(meta, 'mermaid-command', options.command)

  if options.format ~= 'pdf' and options.format ~= 'png' and options.format ~= 'svg' then
    error('Unsupported mermaid-format "' .. options.format .. '". Use pdf, png, or svg.')
  end
end

function CodeBlock(block)
  if not has_class(block.classes, 'mermaid') then
    return nil
  end

  local caption = block.attributes.caption or block.attributes.title or 'Mermaid diagram'
  return render_mermaid(block.text, {pandoc.Str(caption)})
end
