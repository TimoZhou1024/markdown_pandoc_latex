$ErrorActionPreference = 'Stop'

$Root = Resolve-Path (Join-Path $PSScriptRoot '..')
$OutDir = Join-Path $Root 'output\tests'
$RenderDir = Join-Path $OutDir 'rendered'
New-Item -ItemType Directory -Force -Path $OutDir | Out-Null

Get-ChildItem $OutDir -Filter '*.pdf' -File -ErrorAction SilentlyContinue | Remove-Item -Force
if (Test-Path $RenderDir) {
    Get-ChildItem $RenderDir -Filter '*.png' -File -ErrorAction SilentlyContinue | Remove-Item -Force
}

$tests = @(
    'tests/chinese.md',
    'tests/math.md',
    'tests/unicode-math.md',
    'tests/tables.md',
    'tests/figures.md',
    'tests/codeblocks.md',
    'tests/mermaid.md',
    'tests/styles.md',
    'tests/full.md'
)

$styles = @('default', 'academic', 'technical', 'minimal')

foreach ($test in $tests) {
    $name = [IO.Path]::GetFileNameWithoutExtension($test)
    foreach ($style in $styles) {
        $output = Join-Path $OutDir "$name-$style.pdf"
        & (Join-Path $PSScriptRoot 'build.ps1') $test -Style $style -OutputFile $output
    }
}

if (Get-Command 'pdftoppm' -ErrorAction SilentlyContinue) {
    New-Item -ItemType Directory -Force -Path $RenderDir | Out-Null
    Get-ChildItem $OutDir -Filter '*.pdf' | ForEach-Object {
        $prefix = Join-Path $RenderDir ([IO.Path]::GetFileNameWithoutExtension($_.Name))
        pdftoppm -png -f 1 -singlefile $_.FullName $prefix | Out-Null
    }
    Write-Host "Rendered first pages to $RenderDir"
} else {
    Write-Host "pdftoppm was not found; skipped visual render checks."
}
