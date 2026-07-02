$ErrorActionPreference = "Stop"

function Escape-Xml([string]$s) {
  if ($null -eq $s) { return "" }
  return [System.Security.SecurityElement]::Escape($s)
}

function Col-Name([int]$n) {
  $name = ""
  while ($n -gt 0) {
    $n--
    $name = [char](65 + ($n % 26)) + $name
    $n = [math]::Floor($n / 26)
  }
  return $name
}

function Safe-SheetName([string]$name) {
  $s = ($name -replace '[:\\/\?\*\[\]]', ' ').Trim()
  if ($s.Length -gt 31) { $s = $s.Substring(0, 31) }
  if (-not $s) { $s = "Sheet" }
  return $s
}

function Write-Utf8($Path, [string]$Text) {
  $enc = New-Object System.Text.UTF8Encoding($false)
  [System.IO.File]::WriteAllText($Path, $Text, $enc)
}

function Normalize-Table($rows) {
  $list = @($rows)
  if ($list.Count -eq 0) { return @{ Headers = @("Status"); Rows = @([ordered]@{ Status = "No rows" }) } }
  $headers = @()
  foreach ($r in $list) {
    foreach ($p in $r.PSObject.Properties.Name) {
      if ($headers -notcontains $p) { $headers += $p }
    }
  }
  return @{ Headers = $headers; Rows = $list }
}

function New-XlsxWorkbook($Path, $Sheets) {
  $temp = Join-Path ([IO.Path]::GetTempPath()) ("xlsx_" + [guid]::NewGuid().ToString("N"))
  New-Item -ItemType Directory -Force -Path $temp | Out-Null
  New-Item -ItemType Directory -Force -Path (Join-Path $temp "_rels") | Out-Null
  New-Item -ItemType Directory -Force -Path (Join-Path $temp "xl") | Out-Null
  New-Item -ItemType Directory -Force -Path (Join-Path $temp "xl\_rels") | Out-Null
  New-Item -ItemType Directory -Force -Path (Join-Path $temp "xl\worksheets") | Out-Null

  @'
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
  <Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
  <Default Extension="xml" ContentType="application/xml"/>
  <Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>
  <Override PartName="/xl/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml"/>
</Types>
'@ | ForEach-Object { Write-Utf8 (Join-Path $temp "[Content_Types].xml") $_ }

  @'
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/>
</Relationships>
'@ | ForEach-Object { Write-Utf8 (Join-Path $temp "_rels\.rels") $_ }

  @'
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<styleSheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">
  <fonts count="2">
    <font><sz val="11"/><name val="Calibri"/></font>
    <font><b/><sz val="11"/><color rgb="FFFFFFFF"/><name val="Calibri"/></font>
  </fonts>
  <fills count="3">
    <fill><patternFill patternType="none"/></fill>
    <fill><patternFill patternType="gray125"/></fill>
    <fill><patternFill patternType="solid"><fgColor rgb="FF1F4E78"/><bgColor indexed="64"/></patternFill></fill>
  </fills>
  <borders count="1"><border><left/><right/><top/><bottom/><diagonal/></border></borders>
  <cellStyleXfs count="1"><xf numFmtId="0" fontId="0" fillId="0" borderId="0"/></cellStyleXfs>
  <cellXfs count="2">
    <xf numFmtId="0" fontId="0" fillId="0" borderId="0" xfId="0"/>
    <xf numFmtId="0" fontId="1" fillId="2" borderId="0" xfId="0" applyFont="1" applyFill="1"/>
  </cellXfs>
  <cellStyles count="1"><cellStyle name="Normal" xfId="0" builtinId="0"/></cellStyles>
</styleSheet>
'@ | ForEach-Object { Write-Utf8 (Join-Path $temp "xl\styles.xml") $_ }

  $contentTypes = [System.IO.File]::ReadAllText((Join-Path $temp "[Content_Types].xml"))
  $sheetDefs = New-Object System.Text.StringBuilder
  $relsDefs = New-Object System.Text.StringBuilder
  [void]$relsDefs.AppendLine('<?xml version="1.0" encoding="UTF-8" standalone="yes"?>')
  [void]$relsDefs.AppendLine('<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">')

  for ($i = 0; $i -lt $Sheets.Count; $i++) {
    $sheetId = $i + 1
    $sheetName = Safe-SheetName $Sheets[$i].Name
    $data = Normalize-Table $Sheets[$i].Rows
    $headers = @($data.Headers)
    $rows = @($data.Rows)
    $lastCol = Col-Name ([Math]::Max(1, $headers.Count))
    $lastRow = [Math]::Max(1, $rows.Count + 1)
    $autoRef = "A1:$lastCol$lastRow"

    $xml = New-Object System.Text.StringBuilder
    [void]$xml.AppendLine('<?xml version="1.0" encoding="UTF-8" standalone="yes"?>')
    [void]$xml.AppendLine('<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">')
    [void]$xml.AppendLine('<sheetViews><sheetView workbookViewId="0"><pane ySplit="1" topLeftCell="A2" activePane="bottomLeft" state="frozen"/></sheetView></sheetViews>')
    [void]$xml.AppendLine('<cols>')
    for ($c = 1; $c -le $headers.Count; $c++) {
      [void]$xml.AppendLine("<col min=`"$c`" max=`"$c`" width=`"24`" customWidth=`"1`"/>")
    }
    [void]$xml.AppendLine('</cols>')
    [void]$xml.AppendLine('<sheetData>')
    [void]$xml.Append('<row r="1">')
    for ($c = 1; $c -le $headers.Count; $c++) {
      $cellRef = (Col-Name $c) + "1"
      [void]$xml.Append("<c r=`"$cellRef`" t=`"inlineStr`" s=`"1`"><is><t>$(Escape-Xml $headers[$c-1])</t></is></c>")
    }
    [void]$xml.AppendLine('</row>')
    for ($r = 0; $r -lt $rows.Count; $r++) {
      $rowNum = $r + 2
      [void]$xml.Append("<row r=`"$rowNum`">")
      for ($c = 1; $c -le $headers.Count; $c++) {
        $h = $headers[$c-1]
        $value = [string]($rows[$r].PSObject.Properties[$h].Value)
        $cellRef = (Col-Name $c) + $rowNum
        [void]$xml.Append("<c r=`"$cellRef`" t=`"inlineStr`"><is><t>$(Escape-Xml $value)</t></is></c>")
      }
      [void]$xml.AppendLine('</row>')
    }
    [void]$xml.AppendLine('</sheetData>')
    [void]$xml.AppendLine("<autoFilter ref=`"$autoRef`"/>")
    [void]$xml.AppendLine('</worksheet>')
    Write-Utf8 (Join-Path $temp "xl\worksheets\sheet$sheetId.xml") $xml.ToString()

    [void]$sheetDefs.AppendLine("<sheet name=`"$(Escape-Xml $sheetName)`" sheetId=`"$sheetId`" r:id=`"rId$sheetId`"/>")
    [void]$relsDefs.AppendLine("<Relationship Id=`"rId$sheetId`" Type=`"http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet`" Target=`"worksheets/sheet$sheetId.xml`"/>")
    $contentTypes = $contentTypes -replace '</Types>', "  <Override PartName=`"/xl/worksheets/sheet$sheetId.xml`" ContentType=`"application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml`"/>`r`n</Types>"
  }
  [void]$relsDefs.AppendLine('<Relationship Id="rIdStyles" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/>')
  [void]$relsDefs.AppendLine('</Relationships>')
  Write-Utf8 (Join-Path $temp "xl\_rels\workbook.xml.rels") $relsDefs.ToString()
  Write-Utf8 (Join-Path $temp "[Content_Types].xml") $contentTypes

  $workbook = @"
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">
  <sheets>
$($sheetDefs.ToString())
  </sheets>
</workbook>
"@
  Write-Utf8 (Join-Path $temp "xl\workbook.xml") $workbook

  if (Test-Path $Path) { Remove-Item -LiteralPath $Path -Force }
  Add-Type -AssemblyName System.IO.Compression
  Add-Type -AssemblyName System.IO.Compression.FileSystem
  $fs = [System.IO.File]::Open($Path, [System.IO.FileMode]::CreateNew)
  try {
    $zip = New-Object System.IO.Compression.ZipArchive($fs, [System.IO.Compression.ZipArchiveMode]::Create)
    try {
      foreach ($file in [System.IO.Directory]::GetFiles($temp, "*", [System.IO.SearchOption]::AllDirectories)) {
        $relative = $file.Substring($temp.Length).TrimStart('\', '/')
        $entryName = $relative -replace '\\', '/'
        $entry = $zip.CreateEntry($entryName)
        $entryStream = $entry.Open()
        try {
          $input = [System.IO.File]::OpenRead($file)
          try { $input.CopyTo($entryStream) } finally { $input.Dispose() }
        } finally {
          $entryStream.Dispose()
        }
      }
    } finally {
      $zip.Dispose()
    }
  } finally {
    $fs.Dispose()
  }
  Remove-Item -LiteralPath $temp -Recurse -Force
}

$outDir = "C:\Users\User\Documents\Codex\2026-06-29\https-chatgpt-com-share-6a427718-0f80\outputs\Music_Media_Cluster_Prospecting_Master"

$prospects = Import-Csv (Join-Path $outDir "14_master_company_database_v1_clean_deduped.csv")
$tierA = @($prospects | Where-Object Tier -eq "A")
$tierB = @($prospects | Where-Object Tier -eq "B")
$tierC = @($prospects | Where-Object Tier -eq "C")
$events = Import-Csv (Join-Path $outDir "19_existing_festival_event_database.csv")
$oldSponsors = Import-Csv (Join-Path $outDir "20_existing_festival_sponsor_partner_database.csv")
$festivalProspects = Import-Csv (Join-Path $outDir "21_existing_festival_based_prospect_database.csv")
$queue = Import-Csv (Join-Path $outDir "23_music_festival_research_queue.csv")
$newSponsors = Import-Csv (Join-Path $outDir "26_structured_festival_sponsor_partner_intelligence_v1.csv")
$targetsPath = Join-Path $outDir "27_contact_targets_for_200_contact_build_v2.csv"
if (-not (Test-Path $targetsPath)) { $targetsPath = Join-Path $outDir "27_contact_targets_for_200_contact_build.csv" }
$targets = Import-Csv $targetsPath
$verified = Import-Csv (Join-Path $outDir "28_verified_contact_database_v0.csv")
$review = Import-Csv (Join-Path $outDir "15_weak_unclear_and_alias_review.csv")
$scoring = Import-Csv (Join-Path $outDir "16_master_scoring_sheet_v1.csv")

$mergedSponsors = @()
function PropVal($row, [int]$index) {
  if ($row.PSObject.Properties.Count -le $index) { return "" }
  return [string]$row.PSObject.Properties[$index].Value
}
foreach ($r in $oldSponsors) {
  $mergedSponsors += [pscustomobject][ordered]@{
    Festival = PropVal $r 10
    Year = PropVal $r 11
    Company = PropVal $r 3
    Category = PropVal $r 4
    ObservedParticipation = PropVal $r 12
    PackageAnalogForFolkFusion = PropVal $r 13
    SourceURL = PropVal $r 15
    Confidence = "Medium"
    ProspectRelevance = ""
    Notes = PropVal $r 14
  }
}
foreach ($r in $newSponsors) { $mergedSponsors += $r }
$mergedSponsors | Export-Csv -NoTypeInformation -Encoding UTF8 (Join-Path $outDir "30_master_sponsor_partner_intelligence_merged.csv")

$status = @(
  [pscustomobject][ordered]@{Metric="Clean prospects"; Value=$prospects.Count; Status="Partial, usable"; Notes="Not exhaustive. Needs alias cleanup and contact enrichment."}
  [pscustomobject][ordered]@{Metric="Tier A prospects"; Value=$tierA.Count; Status="Usable"; Notes="Good first outreach batch."}
  [pscustomobject][ordered]@{Metric="Existing festival/event rows"; Value=$events.Count; Status="Partial"; Notes="Not all festivals, not complete 18-month coverage."}
  [pscustomobject][ordered]@{Metric="Old sponsor/partner rows"; Value=$oldSponsors.Count; Status="Partial"; Notes="From old database."}
  [pscustomobject][ordered]@{Metric="New structured sponsor rows"; Value=$newSponsors.Count; Status="Growing"; Notes="Extracted from official sources for 5 festivals."}
  [pscustomobject][ordered]@{Metric="Merged sponsor intelligence rows"; Value=$mergedSponsors.Count; Status="Partial"; Notes="Old + new sponsor/partner intelligence."}
  [pscustomobject][ordered]@{Metric="Festival research queue"; Value=$queue.Count; Status="Ready"; Notes="50 festivals/events to research."}
  [pscustomobject][ordered]@{Metric="Contact target slots"; Value=$targets.Count; Status="Ready"; Notes="Targets for building 200 contacts."}
  [pscustomobject][ordered]@{Metric="Verified contacts"; Value=$verified.Count; Status="Not enough"; Notes="Only routing contacts so far, not 200 named contacts."}
  [pscustomobject][ordered]@{Metric="Do we have all music festivals 18 months back?"; Value="No"; Status="Gap"; Notes="Needs systematic expansion and source validation."}
)

New-XlsxWorkbook -Path (Join-Path $outDir "31_MMC_Folk_Fusion_MASTER_READABLE_UPDATED.xlsx") -Sheets @(
  @{Name="Status"; Rows=$status},
  @{Name="Prospects Clean"; Rows=$prospects},
  @{Name="Tier A"; Rows=$tierA},
  @{Name="Sponsor Intelligence"; Rows=$mergedSponsors},
  @{Name="Existing Festivals"; Rows=$events},
  @{Name="Research Queue"; Rows=$queue},
  @{Name="Contact Targets"; Rows=$targets},
  @{Name="Verified Contacts"; Rows=$verified},
  @{Name="Review Queue"; Rows=$review},
  @{Name="Scoring Sheet"; Rows=$scoring}
)

New-XlsxWorkbook -Path (Join-Path $outDir "32_Prospects_and_Tiers_READABLE_UPDATED.xlsx") -Sheets @(
  @{Name="All Prospects"; Rows=$prospects},
  @{Name="Tier A"; Rows=$tierA},
  @{Name="Tier B"; Rows=$tierB},
  @{Name="Tier C"; Rows=$tierC},
  @{Name="Scoring Sheet"; Rows=$scoring},
  @{Name="Review Queue"; Rows=$review}
)

New-XlsxWorkbook -Path (Join-Path $outDir "33_Festival_Sponsor_Intelligence_READABLE_UPDATED.xlsx") -Sheets @(
  @{Name="Status"; Rows=$status},
  @{Name="Merged Sponsors"; Rows=$mergedSponsors},
  @{Name="New Structured Sponsors"; Rows=$newSponsors},
  @{Name="Old Sponsors"; Rows=$oldSponsors},
  @{Name="Existing Festivals"; Rows=$events},
  @{Name="Research Queue"; Rows=$queue},
  @{Name="Festival Prospects"; Rows=$festivalProspects}
)

New-XlsxWorkbook -Path (Join-Path $outDir "34_Contacts_200_Target_READABLE_UPDATED.xlsx") -Sheets @(
  @{Name="Status"; Rows=$status},
  @{Name="Contact Targets"; Rows=$targets},
  @{Name="Verified Contacts"; Rows=$verified},
  @{Name="Tier A Companies"; Rows=$tierA},
  @{Name="Sponsor High Relevance"; Rows=@($newSponsors | Where-Object ProspectRelevance -eq "High")}
)

"Created readable workbooks in $outDir"
