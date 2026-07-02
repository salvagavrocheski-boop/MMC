$ErrorActionPreference = "Stop"

function Escape-Xml([string]$s) {
  if ($null -eq $s) { return "" }
  return [System.Security.SecurityElement]::Escape($s)
}

function Write-Utf8($Path, [string]$Text) {
  $enc = New-Object System.Text.UTF8Encoding($false)
  [System.IO.File]::WriteAllText($Path, $Text, $enc)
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

function Parse-Score100([string]$score) {
  if (-not $score) { return "" }
  $m = [regex]::Match($score, '\d+([.,]\d+)?')
  if (-not $m.Success) { return "" }
  $v = [double]::Parse(($m.Value -replace ',', '.'), [Globalization.CultureInfo]::InvariantCulture)
  if ($v -le 10) { $v = $v * 10 }
  return [int][math]::Round($v)
}

function Readiness($row) {
  $missing = @()
  if (-not $row.Website) { $missing += "website" }
  if (-not $row.DecisionMaker) { $missing += "decision maker" }
  if (-not $row.RecommendedPackage) { $missing += "package" }
  if (-not $row.Tier) { $missing += "tier" }
  if ($missing.Count -eq 0) { return "Ready for contact enrichment" }
  return "Needs " + ($missing -join ", ")
}

function Normalize-Rows($rows) {
  @($rows | ForEach-Object {
    $fit = Parse-Score100 $_.Score
    [pscustomobject][ordered]@{
      Tier = if ($_.Tier) { $_.Tier } else { "REVIEW" }
      FitScore100 = $fit
      Company = $_.Company
      ICP = $_.ICPCategory
      Industry = $_.Industry
      Location = $_.Location
      RecommendedPackage = $_.RecommendedPackage
      DecisionMaker = $_.DecisionMaker
      Website = $_.Website
      OutreachAngle = $_.OutreachAngle
      Readiness = Readiness $_
      Source = $_.AllSources
    }
  })
}

function Style-For-Row($row) {
  if ($row.Tier -eq "A") { return 2 }
  if ($row.Tier -eq "B") { return 3 }
  if ($row.Tier -eq "C") { return 4 }
  if ($row.Tier -eq "REVIEW") { return 5 }
  return 0
}

function Style-For-Score($score) {
  if ($score -eq "") { return 5 }
  $n = [int]$score
  if ($n -ge 80) { return 6 }
  if ($n -ge 65) { return 7 }
  return 8
}

function New-XlsxWorkbook($Path, $Sheets) {
  Add-Type -AssemblyName System.IO.Compression
  Add-Type -AssemblyName System.IO.Compression.FileSystem

  $temp = Join-Path ([IO.Path]::GetTempPath()) ("xlsx_visual_" + [guid]::NewGuid().ToString("N"))
  New-Item -ItemType Directory -Force -Path $temp | Out-Null
  New-Item -ItemType Directory -Force -Path (Join-Path $temp "_rels") | Out-Null
  New-Item -ItemType Directory -Force -Path (Join-Path $temp "xl") | Out-Null
  New-Item -ItemType Directory -Force -Path (Join-Path $temp "xl\_rels") | Out-Null
  New-Item -ItemType Directory -Force -Path (Join-Path $temp "xl\worksheets") | Out-Null

  Write-Utf8 (Join-Path $temp "[Content_Types].xml") @'
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
  <Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
  <Default Extension="xml" ContentType="application/xml"/>
  <Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>
  <Override PartName="/xl/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml"/>
</Types>
'@
  Write-Utf8 (Join-Path $temp "_rels\.rels") @'
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/>
</Relationships>
'@
  Write-Utf8 (Join-Path $temp "xl\styles.xml") @'
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<styleSheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">
  <fonts count="3">
    <font><sz val="11"/><name val="Calibri"/></font>
    <font><b/><sz val="11"/><color rgb="FFFFFFFF"/><name val="Calibri"/></font>
    <font><b/><sz val="12"/><name val="Calibri"/></font>
  </fonts>
  <fills count="9">
    <fill><patternFill patternType="none"/></fill>
    <fill><patternFill patternType="gray125"/></fill>
    <fill><patternFill patternType="solid"><fgColor rgb="FF1F4E78"/><bgColor indexed="64"/></patternFill></fill>
    <fill><patternFill patternType="solid"><fgColor rgb="FFD9EAD3"/><bgColor indexed="64"/></patternFill></fill>
    <fill><patternFill patternType="solid"><fgColor rgb="FFFFF2CC"/><bgColor indexed="64"/></patternFill></fill>
    <fill><patternFill patternType="solid"><fgColor rgb="FFEADCF8"/><bgColor indexed="64"/></patternFill></fill>
    <fill><patternFill patternType="solid"><fgColor rgb="FFFCE4D6"/><bgColor indexed="64"/></patternFill></fill>
    <fill><patternFill patternType="solid"><fgColor rgb="FF93C47D"/><bgColor indexed="64"/></patternFill></fill>
    <fill><patternFill patternType="solid"><fgColor rgb="FFFFD966"/><bgColor indexed="64"/></patternFill></fill>
  </fills>
  <borders count="2">
    <border><left/><right/><top/><bottom/><diagonal/></border>
    <border><left style="thin"><color rgb="FFD9E1F2"/></left><right style="thin"><color rgb="FFD9E1F2"/></right><top style="thin"><color rgb="FFD9E1F2"/></top><bottom style="thin"><color rgb="FFD9E1F2"/></bottom><diagonal/></border>
  </borders>
  <cellStyleXfs count="1"><xf numFmtId="0" fontId="0" fillId="0" borderId="0"/></cellStyleXfs>
  <cellXfs count="9">
    <xf numFmtId="0" fontId="0" fillId="0" borderId="1" xfId="0" applyBorder="1"/>
    <xf numFmtId="0" fontId="1" fillId="2" borderId="1" xfId="0" applyFont="1" applyFill="1" applyBorder="1"/>
    <xf numFmtId="0" fontId="0" fillId="3" borderId="1" xfId="0" applyFill="1" applyBorder="1"/>
    <xf numFmtId="0" fontId="0" fillId="4" borderId="1" xfId="0" applyFill="1" applyBorder="1"/>
    <xf numFmtId="0" fontId="0" fillId="5" borderId="1" xfId="0" applyFill="1" applyBorder="1"/>
    <xf numFmtId="0" fontId="0" fillId="6" borderId="1" xfId="0" applyFill="1" applyBorder="1"/>
    <xf numFmtId="0" fontId="2" fillId="7" borderId="1" xfId="0" applyFont="1" applyFill="1" applyBorder="1"/>
    <xf numFmtId="0" fontId="2" fillId="8" borderId="1" xfId="0" applyFont="1" applyFill="1" applyBorder="1"/>
    <xf numFmtId="0" fontId="2" fillId="6" borderId="1" xfId="0" applyFont="1" applyFill="1" applyBorder="1"/>
  </cellXfs>
  <cellStyles count="1"><cellStyle name="Normal" xfId="0" builtinId="0"/></cellStyles>
</styleSheet>
'@

  $contentTypes = [System.IO.File]::ReadAllText((Join-Path $temp "[Content_Types].xml"))
  $sheetDefs = New-Object System.Text.StringBuilder
  $relsDefs = New-Object System.Text.StringBuilder
  [void]$relsDefs.AppendLine('<?xml version="1.0" encoding="UTF-8" standalone="yes"?>')
  [void]$relsDefs.AppendLine('<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">')

  for ($i = 0; $i -lt $Sheets.Count; $i++) {
    $sheetId = $i + 1
    $name = Safe-SheetName $Sheets[$i].Name
    $rows = @($Sheets[$i].Rows)
    $headers = @($Sheets[$i].Headers)
    if ($headers.Count -eq 0 -and $rows.Count -gt 0) { $headers = @($rows[0].PSObject.Properties.Name) }
    if ($headers.Count -eq 0) { $headers = @("Status") }
    if ($rows.Count -eq 0) { $rows = @([pscustomobject]@{Status="No rows"}) }
    $lastCol = Col-Name $headers.Count
    $lastRow = $rows.Count + 1
    $autoRef = "A1:$lastCol$lastRow"

    $xml = New-Object System.Text.StringBuilder
    [void]$xml.AppendLine('<?xml version="1.0" encoding="UTF-8" standalone="yes"?>')
    [void]$xml.AppendLine('<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">')
    [void]$xml.AppendLine('<sheetViews><sheetView workbookViewId="0"><pane ySplit="1" topLeftCell="A2" activePane="bottomLeft" state="frozen"/></sheetView></sheetViews>')
    [void]$xml.AppendLine('<cols>')
    for ($c = 1; $c -le $headers.Count; $c++) {
      $w = if ($headers[$c-1] -match 'Outreach|Source|Readiness') { 42 } elseif ($headers[$c-1] -match 'Company|Package|Decision') { 28 } else { 18 }
      [void]$xml.AppendLine("<col min=`"$c`" max=`"$c`" width=`"$w`" customWidth=`"1`"/>")
    }
    [void]$xml.AppendLine('</cols><sheetData>')
    [void]$xml.Append('<row r="1">')
    for ($c = 1; $c -le $headers.Count; $c++) {
      $ref = (Col-Name $c) + "1"
      [void]$xml.Append("<c r=`"$ref`" t=`"inlineStr`" s=`"1`"><is><t>$(Escape-Xml $headers[$c-1])</t></is></c>")
    }
    [void]$xml.AppendLine('</row>')
    for ($r = 0; $r -lt $rows.Count; $r++) {
      $rowNum = $r + 2
      $rowStyle = Style-For-Row $rows[$r]
      [void]$xml.Append("<row r=`"$rowNum`">")
      for ($c = 1; $c -le $headers.Count; $c++) {
        $h = $headers[$c-1]
        $value = [string]($rows[$r].PSObject.Properties[$h].Value)
        $style = $rowStyle
        if ($h -eq "FitScore100") { $style = Style-For-Score $value }
        $ref = (Col-Name $c) + $rowNum
        [void]$xml.Append("<c r=`"$ref`" t=`"inlineStr`" s=`"$style`"><is><t>$(Escape-Xml $value)</t></is></c>")
      }
      [void]$xml.AppendLine('</row>')
    }
    [void]$xml.AppendLine('</sheetData>')
    [void]$xml.AppendLine("<autoFilter ref=`"$autoRef`"/>")
    [void]$xml.AppendLine('</worksheet>')
    Write-Utf8 (Join-Path $temp "xl\worksheets\sheet$sheetId.xml") $xml.ToString()

    [void]$sheetDefs.AppendLine("<sheet name=`"$(Escape-Xml $name)`" sheetId=`"$sheetId`" r:id=`"rId$sheetId`"/>")
    [void]$relsDefs.AppendLine("<Relationship Id=`"rId$sheetId`" Type=`"http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet`" Target=`"worksheets/sheet$sheetId.xml`"/>")
    $contentTypes = $contentTypes -replace '</Types>', "  <Override PartName=`"/xl/worksheets/sheet$sheetId.xml`" ContentType=`"application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml`"/>`r`n</Types>"
  }
  [void]$relsDefs.AppendLine('<Relationship Id="rIdStyles" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/>')
  [void]$relsDefs.AppendLine('</Relationships>')
  Write-Utf8 (Join-Path $temp "xl\_rels\workbook.xml.rels") $relsDefs.ToString()
  Write-Utf8 (Join-Path $temp "[Content_Types].xml") $contentTypes
  Write-Utf8 (Join-Path $temp "xl\workbook.xml") @"
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">
  <sheets>
$($sheetDefs.ToString())
  </sheets>
</workbook>
"@

  if (Test-Path $Path) { Remove-Item -LiteralPath $Path -Force }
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
        } finally { $entryStream.Dispose() }
      }
    } finally { $zip.Dispose() }
  } finally { $fs.Dispose() }
  Remove-Item -LiteralPath $temp -Recurse -Force
}

$outDir = "C:\Users\User\Documents\Codex\2026-06-29\https-chatgpt-com-share-6a427718-0f80\outputs\Music_Media_Cluster_Prospecting_Master"
$db = Import-Csv (Join-Path $outDir "14_master_company_database_v1_clean_deduped.csv")
$visual = Normalize-Rows $db
$tierA = @($visual | Where-Object Tier -eq "A" | Sort-Object @{Expression={ if($_.FitScore100){-[int]$_.FitScore100}else{0} }}, Company)
$tierB = @($visual | Where-Object Tier -eq "B" | Sort-Object @{Expression={ if($_.FitScore100){-[int]$_.FitScore100}else{0} }}, Company)
$tierC = @($visual | Where-Object Tier -eq "C" | Sort-Object @{Expression={ if($_.FitScore100){-[int]$_.FitScore100}else{0} }}, Company)
$review = @($visual | Where-Object Tier -eq "REVIEW" | Sort-Object Company)
$all = @($visual | Sort-Object @{Expression={ if($_.Tier -eq "A"){1}elseif($_.Tier -eq "B"){2}elseif($_.Tier -eq "C"){3}else{4} }}, @{Expression={ if($_.FitScore100){-[int]$_.FitScore100}else{0} }}, Company)

$dashboard = @(
  [pscustomobject][ordered]@{Metric="Tier A - call first"; Count=$tierA.Count; Meaning="Highest fit / first outreach batch"; Color="Green"}
  [pscustomobject][ordered]@{Metric="Tier B - validate"; Count=$tierB.Count; Meaning="Good fit, but needs more validation/contact work"; Color="Yellow"}
  [pscustomobject][ordered]@{Metric="Tier C - nurture"; Count=$tierC.Count; Meaning="Lower priority or future MMC potential"; Color="Purple"}
  [pscustomobject][ordered]@{Metric="Needs Tier / Review"; Count=$review.Count; Meaning="Missing tier or data; clean up before outreach"; Color="Orange"}
  [pscustomobject][ordered]@{Metric="Total prospects"; Count=$visual.Count; Meaning="All prospects in the master tier database"; Color="Blue"}
)

$legend = @(
  [pscustomobject][ordered]@{Tier="A"; Fit="80-100 or strong commercial hypothesis"; Action="Call first / find DM immediately"; Color="Green"}
  [pscustomobject][ordered]@{Tier="B"; Fit="60-79 or good but less direct fit"; Action="Enrichment and second outreach batch"; Color="Yellow"}
  [pscustomobject][ordered]@{Tier="C"; Fit="Nurture / future MMC potential"; Action="Not first sales focus"; Color="Purple"}
  [pscustomobject][ordered]@{Tier="REVIEW"; Fit="Missing tier/website/decision maker/package"; Action="Cleanup first"; Color="Orange"}
)

New-XlsxWorkbook -Path (Join-Path $outDir "32_Prospects_and_Tiers_VISUAL.xlsx") -Sheets @(
  @{Name="Dashboard"; Headers=@("Metric","Count","Meaning","Color"); Rows=$dashboard},
  @{Name="Tier Legend"; Headers=@("Tier","Fit","Action","Color"); Rows=$legend},
  @{Name="ALL Visual Tier List"; Headers=@("Tier","FitScore100","Company","ICP","Industry","Location","RecommendedPackage","DecisionMaker","Website","OutreachAngle","Readiness","Source"); Rows=$all},
  @{Name="Tier A - Call First"; Headers=@("Tier","FitScore100","Company","ICP","Industry","Location","RecommendedPackage","DecisionMaker","Website","OutreachAngle","Readiness","Source"); Rows=$tierA},
  @{Name="Tier B - Validate"; Headers=@("Tier","FitScore100","Company","ICP","Industry","Location","RecommendedPackage","DecisionMaker","Website","OutreachAngle","Readiness","Source"); Rows=$tierB},
  @{Name="Tier C - Nurture"; Headers=@("Tier","FitScore100","Company","ICP","Industry","Location","RecommendedPackage","DecisionMaker","Website","OutreachAngle","Readiness","Source"); Rows=$tierC},
  @{Name="Needs Tier Review"; Headers=@("Tier","FitScore100","Company","ICP","Industry","Location","RecommendedPackage","DecisionMaker","Website","OutreachAngle","Readiness","Source"); Rows=$review}
)

"Created visual tier workbook"
