# Counts physical and code lines for this project.
# Physical = all lines. Code = nonblank lines that are not comment-only.
# Apex (.cls/.trigger): comments are // and /* ... */ blocks.
# Aura JS: // and /* */. Aura markup (.cmp/.app/.evt) and XML: <!-- --> comments.
# Application = force-app code (excluding *Test.cls); Tests = *Test.cls; Design = object/permission/xml metadata;
# Scripts and docs are reported separately and excluded from the code totals.
param([string]$Root = (Join-Path $PSScriptRoot '..'))
$ErrorActionPreference = 'Stop'
$force = Join-Path $Root 'force-app'

function Strip-Comments([string]$text, [string]$ext) {
    if ($ext -in '.cls', '.trigger', '.js', '.css') {
        $text = [regex]::Replace($text, '/\*[\s\S]*?\*/', '')
        $text = [regex]::Replace($text, '(?m)^\s*//.*$', '')
    } elseif ($ext -in '.cmp', '.app', '.evt', '.xml', '.object', '.permissionset') {
        $text = [regex]::Replace($text, '<!--[\s\S]*?-->', '')
    }
    return $text
}

$rows = @()
Get-ChildItem -Path $force -Recurse -File | Where-Object { $_.Name -notlike '*-meta.xml' } | ForEach-Object {
    $ext = $_.Extension.ToLower()
    if ($_.Name -like '*.object' -or $_.Name -like '*.permissionset-meta.xml') { $ext = '.xml' }
    $rel = $_.FullName.Substring($Root.Length).TrimStart('\','/')
    $raw = Get-Content -LiteralPath $_.FullName -Raw
    $physical = (Get-Content -LiteralPath $_.FullName).Count
    $code = ((Strip-Comments $raw $ext) -split "`r?`n" | Where-Object { $_.Trim() -ne '' }).Count
    $category = if ($_.Name -match 'Test\.cls$') { 'Tests' }
                elseif ($_.Extension -in '.cls', '.trigger', '.js', '.css') { 'Application' }
                elseif ($_.Extension -in '.cmp', '.app', '.evt') { 'Markup (Aura)' }
                else { 'Design / metadata' }
    $rows += [pscustomobject]@{ File = $rel; Category = $category; Physical = $physical; Code = $code }
}

$rows | Sort-Object Category, File | Format-Table -AutoSize | Out-String -Width 250
$rows | Group-Object Category | ForEach-Object {
    [pscustomobject]@{ Category = $_.Name; Files = $_.Count
        Physical = ($_.Group | Measure-Object Physical -Sum).Sum
        Code = ($_.Group | Measure-Object Code -Sum).Sum }
} | Format-Table -AutoSize | Out-String -Width 250
$appCode = ($rows | Where-Object Category -eq 'Application' | Measure-Object Code -Sum).Sum
$testCode = ($rows | Where-Object Category -eq 'Tests' | Measure-Object Code -Sum).Sum
"Application + tests code lines (nonblank, non-comment): $($appCode + $testCode)"
"Design/markup code lines reported separately: $((($rows | Where-Object { $_.Category -in 'Markup (Aura)','Design / metadata' }) | Measure-Object Code -Sum).Sum)"
