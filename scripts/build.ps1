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

Push-Location $Root
try {
    $defaultsPath = (Resolve-Path (Join-Path $Root "defaults/$Style.yaml")).Path
    $templatePath = (Resolve-Path (Join-Path $Root "templates/chinese-pdf.latex")).Path
    $codePathsFilter = (Resolve-Path (Join-Path $Root "filters/code-paths.lua")).Path
    $unicodeMathFilter = (Resolve-Path (Join-Path $Root "filters/unicode-math-text.lua")).Path
    $mermaidFilter = (Resolve-Path (Join-Path $Root "filters/mermaid.lua")).Path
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
