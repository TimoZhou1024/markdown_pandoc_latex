param(
    [Parameter(Mandatory = $true, Position = 0)]
    [string]$InputFile,

    [Parameter(Position = 1)]
    [ValidateSet('default', 'academic', 'technical', 'minimal')]
    [string]$Style = 'default',

    [string]$OutputFile = ''
)

$ErrorActionPreference = 'Stop'

$Root = Resolve-Path (Join-Path $PSScriptRoot '..')

if ([IO.Path]::IsPathRooted($InputFile)) {
    $InputPath = Resolve-Path -Path $InputFile
} else {
    $InputPath = Resolve-Path -Path (Join-Path $Root $InputFile)
}

$InputDir = Split-Path -Parent $InputPath

if (-not $OutputFile) {
    $name = [IO.Path]::GetFileNameWithoutExtension($InputPath)
    $OutputFile = Join-Path $Root "output\$name-$Style.pdf"
} elseif (-not [IO.Path]::IsPathRooted($OutputFile)) {
    $OutputFile = Join-Path $Root $OutputFile
}

$OutputDir = Split-Path -Parent $OutputFile
New-Item -ItemType Directory -Force -Path $OutputDir | Out-Null

foreach ($command in @('pandoc', 'xelatex')) {
    if (-not (Get-Command $command -ErrorAction SilentlyContinue)) {
        throw "$command was not found on PATH."
    }
}

if (-not (Get-Command 'mmdc' -ErrorAction SilentlyContinue)) {
    throw "mmdc was not found on PATH. Install Mermaid CLI with: npm install -g @mermaid-js/mermaid-cli"
}

Push-Location $InputDir
try {
    $defaultsPath = Join-Path $Root "defaults/$Style.yaml"
    $templatePath = Join-Path $Root "templates/chinese-pdf.latex"
    $codePathsFilter = Join-Path $Root "filters/code-paths.lua"
    $unicodeMathFilter = Join-Path $Root "filters/unicode-math-text.lua"
    $mermaidFilter = Join-Path $Root "filters/mermaid.lua"
    $resourcePath = @(
        '.'
        $InputDir
        $Root
        (Join-Path $Root 'examples')
        (Join-Path $Root 'tests')
        (Join-Path $Root 'assets')
    ) -join ';'

    pandoc `
      --defaults $defaultsPath `
      --template $templatePath `
      --lua-filter $codePathsFilter `
      --lua-filter $unicodeMathFilter `
      --lua-filter $mermaidFilter `
      --resource-path $resourcePath `
      "$InputPath" `
      -o "$OutputFile"
    if ($LASTEXITCODE -ne 0) {
        throw "pandoc failed with exit code $LASTEXITCODE"
    }
}
finally {
    Pop-Location
}

Write-Host "Wrote $OutputFile"
