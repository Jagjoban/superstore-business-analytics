param(
  [string]$InputPath = (Join-Path $PSScriptRoot '..\\data\\Superstore.csv.xlsx'),
  [string]$CleanPath = (Join-Path $PSScriptRoot '..\data\superstore_clean.csv'),
  [string]$ReportPath = (Join-Path $PSScriptRoot '..\reports\eda_initial.md')
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression.FileSystem
$archive = [System.IO.Compression.ZipFile]::OpenRead((Resolve-Path -LiteralPath $InputPath))
function Read-WorkbookXml([string]$entryName) {
  $entry = $archive.GetEntry($entryName)
  $reader = [System.IO.StreamReader]::new($entry.Open())
  try { return [xml]$reader.ReadToEnd() } finally { $reader.Dispose() }
}
try {
  $sharedDoc = Read-WorkbookXml 'xl/sharedStrings.xml'
  $shared = @($sharedDoc.SelectNodes("//*[local-name()='si']") | ForEach-Object { $_.InnerText })
  $sheet = Read-WorkbookXml 'xl/worksheets/sheet1.xml'
  $rawRows = @()
  foreach ($row in $sheet.SelectNodes("//*[local-name()='sheetData']/*[local-name()='row']")) {
    $record = [ordered]@{}
    foreach ($cell in $row.SelectNodes("./*[local-name()='c']")) {
      $column = $cell.GetAttribute('r') -replace '\d',''
      $valueNode = $cell.SelectSingleNode("./*[local-name()='v']")
      $value = if ($valueNode) { $valueNode.InnerText } else { $null }
      if ($cell.GetAttribute('t') -eq 's' -and $null -ne $value) { $value = $shared[[int]$value] }
      $record[$column] = $value
    }
    $rawRows += ,$record
  }
} finally { $archive.Dispose() }

$headers = @($rawRows[0].Values)
$rows = foreach ($raw in ($rawRows | Select-Object -Skip 1)) {
  [pscustomobject]@{
    'Row ID' = [int]$raw.A; 'Order ID' = $raw.B
    'Order Date' = [datetime]::FromOADate([double]$raw.C)
    'Ship Date' = [datetime]::FromOADate([double]$raw.D)
    'Ship Mode' = $raw.E; 'Customer ID' = $raw.F; 'Customer Name' = $raw.G
    'Segment' = $raw.H; 'Country' = $raw.I; 'City' = $raw.J; 'State' = $raw.K
    'Postal Code' = if ($raw.L) { [int]$raw.L } else { $null }
    'Region' = $raw.M; 'Product ID' = $raw.N; 'Category' = $raw.O
    'Sub-Category' = $raw.P; 'Product Name' = $raw.Q
    'Sales' = [double]$raw.R; 'Quantity' = [int]$raw.S
    'Discount' = [double]$raw.T; 'Profit' = [double]$raw.U
  }
}

# Only exact duplicate records are removed. Repeated order/product combinations are reported separately.
$exactGroups = @($rows | Group-Object { ($_ | ConvertTo-Json -Compress -Depth 3) } | Where-Object Count -gt 1)
$exactDuplicateRows = ($exactGroups | ForEach-Object { $_.Count - 1 } | Measure-Object -Sum).Sum
if ($null -eq $exactDuplicateRows) { $exactDuplicateRows = 0 }
$clean = @($rows | Group-Object { ($_ | ConvertTo-Json -Compress -Depth 3) } | ForEach-Object { $_.Group[0] })
$orderProductGroups = @($clean | Group-Object { $_.'Order ID' + '|' + $_.'Product ID' } | Where-Object Count -gt 1)
$missing = foreach ($name in $clean[0].PSObject.Properties.Name) {
  $n = @($clean | Where-Object { $null -eq $_.$name -or [string]::IsNullOrWhiteSpace([string]$_.$name) }).Count
  if ($n -gt 0) { [pscustomobject]@{Field=$name;Missing=$n} }
}
$badShipDates = @($clean | Where-Object { $_.'Ship Date' -lt $_.'Order Date' }).Count
$badNumeric = @($clean | Where-Object { $_.Sales -lt 0 -or $_.Quantity -le 0 -or $_.Discount -lt 0 -or $_.Discount -gt 1 }).Count
$exportRows = $clean | Select-Object 'Row ID', 'Order ID',
  @{Name='Order Date';Expression={ $_.'Order Date'.ToString('yyyy-MM-dd') }},
  @{Name='Ship Date';Expression={ $_.'Ship Date'.ToString('yyyy-MM-dd') }},
  'Ship Mode', 'Customer ID', 'Customer Name', 'Segment', 'Country', 'City', 'State',
  'Postal Code', 'Region', 'Product ID', 'Category', 'Sub-Category', 'Product Name',
  'Sales', 'Quantity', 'Discount', 'Profit'
$exportRows | Export-Csv -LiteralPath $CleanPath -Encoding utf8

$sales = ($clean | Measure-Object Sales -Sum).Sum
$profit = ($clean | Measure-Object Profit -Sum).Sum
$lossRows = @($clean | Where-Object Profit -lt 0).Count
$discountGroups = $clean | Group-Object Discount | Sort-Object { [double]$_.Name } | ForEach-Object {
  $groupSales = ($_.Group | Measure-Object Sales -Sum).Sum
  $groupProfit = ($_.Group | Measure-Object Profit -Sum).Sum
  [pscustomobject]@{Discount=[double]$_.Name;Rows=$_.Count;Sales=$groupSales;Profit=$groupProfit;Margin=($groupProfit/$groupSales);LossRows=@($_.Group | Where-Object Profit -lt 0).Count}
}
$categoryGroups = $clean | Group-Object Category | ForEach-Object {
  $groupSales = ($_.Group | Measure-Object Sales -Sum).Sum
  $groupProfit = ($_.Group | Measure-Object Profit -Sum).Sum
  [pscustomobject]@{Category=$_.Name;Sales=$groupSales;Profit=$groupProfit;Margin=($groupProfit/$groupSales)}
} | Sort-Object Profit -Descending
$subGroups = $clean | Group-Object 'Sub-Category' | ForEach-Object {
  [pscustomobject]@{Subcategory=$_.Name;Sales=($_.Group | Measure-Object Sales -Sum).Sum;Profit=($_.Group | Measure-Object Profit -Sum).Sum}
} | Sort-Object Profit
$years = $clean | Group-Object { $_.'Order Date'.Year } | Sort-Object Name | ForEach-Object {
  [pscustomobject]@{Year=$_.Name;Sales=($_.Group | Measure-Object Sales -Sum).Sum;Profit=($_.Group | Measure-Object Profit -Sum).Sum}
}

$missingText = if ($missing) { ($missing | ForEach-Object { "| $($_.Field) | $($_.Missing) |" }) -join "`n" } else { '| None | 0 |' }
$categoryText = ($categoryGroups | ForEach-Object { '| {0} | ${1:N2} | ${2:N2} | {3:P2} |' -f $_.Category,$_.Sales,$_.Profit,$_.Margin }) -join "`n"
$subText = ($subGroups | Select-Object -First 5 | ForEach-Object { '| {0} | ${1:N2} | ${2:N2} |' -f $_.Subcategory,$_.Sales,$_.Profit }) -join "`n"
$discountText = ($discountGroups | Where-Object { $_.Discount -ge .3 } | ForEach-Object { '| {0:P0} | {1} | ${2:N2} | ${3:N2} | {4:P2} | {5} |' -f $_.Discount,$_.Rows,$_.Sales,$_.Profit,$_.Margin,$_.LossRows }) -join "`n"
$yearText = ($years | ForEach-Object { '| {0} | ${1:N2} | ${2:N2} |' -f $_.Year,$_.Sales,$_.Profit }) -join "`n"
$report = @"
# Initial data quality and EDA report

## Data quality

- Input rows: $($rows.Count)
- Exact duplicate rows found: $exactDuplicateRows
- Rows after removing exact duplicates: $($clean.Count)
- Duplicate Order ID + Product ID combinations: $($orderProductGroups.Count) combinations. These are flagged for review, not automatically removed because the pair is not guaranteed to be a unique transaction key.
- Missing values:

| Field | Missing rows |
|---|---:|
$missingText

- Ship date earlier than order date: $badShipDates
- Invalid numeric rows (negative sales, nonpositive quantity, or discount outside 0–100%): $badNumeric
- Dates are converted from Excel serial values; sales, profit, discount, and quantity are numeric.

## Overall performance

| Measure | Value |
|---|---:|
| Sales | $($sales.ToString('C2')) |
| Profit | $($profit.ToString('C2')) |
| Profit margin | $(($profit/$sales).ToString('P2')) |
| Loss-making rows | $lossRows of $($clean.Count) |
| Orders | $(($clean.'Order ID' | Sort-Object -Unique).Count) |
| Customers | $(($clean.'Customer ID' | Sort-Object -Unique).Count) |

## Category performance

| Category | Sales | Profit | Margin |
|---|---:|---:|---:|
$categoryText

## Lowest-profit subcategories

| Subcategory | Sales | Profit |
|---|---:|---:|
$subText

## Annual trend

| Year | Sales | Profit |
|---|---:|---:|
$yearText

## Discount and profit signal

Discount levels are compared descriptively. The table lists discount levels of 30% and higher; it does not establish that discounts caused the losses.

| Discount | Rows | Sales | Profit | Margin | Loss rows |
|---:|---:|---:|---:|---:|---:|
$discountText

## Initial interpretation

Furniture has much weaker aggregate margin than the other categories. Tables and Bookcases are the lowest-profit subcategories. Higher discount levels coincide with substantial losses, which is a useful lead for follow-up analysis by product, category, and region. Before proposing changes, check whether this pattern persists within comparable products and customer/market segments.

## Notes

The cleaned CSV is generated locally at `data/superstore_clean.csv` and is ignored by Git by default. This report is reproducible with `powershell -ExecutionPolicy Bypass -File src/clean_and_eda.ps1 -InputPath <path-to-workbook>`.
"@
Set-Content -LiteralPath $ReportPath -Value $report -Encoding utf8
Write-Output "Clean rows: $($clean.Count); exact duplicates removed: $exactDuplicateRows; report: $ReportPath; clean CSV: $CleanPath"





