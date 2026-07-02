$ErrorActionPreference = "Stop"

$root = Resolve-Path "."
$outDir = Join-Path $root "outputs/Music_Media_Cluster_Prospecting_Master"
$shortlistPath = Join-Path $outDir "39_small_regional_festivals_30_shortlist.csv"
$reportPath = Join-Path $outDir "40_SMALL_REGIONAL_FESTIVAL_INTELLIGENCE_REPORT.md"
$prospectsPath = Join-Path $outDir "41_small_regional_festival_sponsor_prospect_map.csv"

$festivals = Import-Csv -Encoding UTF8 $shortlistPath

function Get-PackageHypothesis {
  param([string]$Type, [string]$Relevance)

  $base = @(
    "Brand Zone: mobile sampling, photo point, tasting corner, branded game or family activity.",
    "Trade Partner: local producers, food vendors, wineries, breweries, retailers, regional hospitality.",
    "Official Partner: bank, telecom, fuel, retail, insurance, tourism or municipality-backed sponsor.",
    "Exclusive Partner: one category lock such as beverage, water, coffee, beer, wine, ice cream or payments."
  )

  if ($Type -match "food|culinary|wine|product") {
    $base += "Best fit: food/drink and local-product activation, because the audience is already in tasting/buying mode."
  } elseif ($Type -match "folklore|music") {
    $base += "Best fit: stage, dance, costume, creator/media and community-pride sponsorship."
  } else {
    $base += "Best fit: regional visibility, sampling and community goodwill."
  }

  if ($Relevance -eq "High") {
    $base += "Priority: high for Folk Fusion benchmark because it is close to our mix of culture, live audience and regional identity."
  } else {
    $base += "Priority: medium; useful as a smaller activation model and local partner source."
  }

  return $base
}

function Get-ProspectCategories {
  param([string]$Festival, [string]$Location, [string]$Region, [string]$Type)

  $categories = @(
    [pscustomobject]@{
      Festival = $Festival
      Location = $Location
      Region = $Region
      ProspectCategory = "Municipality / local administration"
      PackageFit = "Institutional partner / location support / stage logistics"
      ContactTarget = "Mayor office, culture department, tourism department"
      Confidence = "High"
    },
    [pscustomobject]@{
      Festival = $Festival
      Location = $Location
      Region = $Region
      ProspectCategory = "Community center / chitalishte / organizer"
      PackageFit = "Program partner / performer sourcing / local cultural authority"
      ContactTarget = "Chairperson, secretary, cultural program coordinator"
      Confidence = "High"
    },
    [pscustomobject]@{
      Festival = $Festival
      Location = $Location
      Region = $Region
      ProspectCategory = "Regional food and beverage producers"
      PackageFit = "Trade Partner / tasting / sampling / market alley"
      ContactTarget = "Owner, marketing, sales manager, export manager"
      Confidence = "Medium"
    },
    [pscustomobject]@{
      Festival = $Festival
      Location = $Location
      Region = $Region
      ProspectCategory = "Regional banks, telecoms, fuel, retail and insurance offices"
      PackageFit = "Official Partner / Brand Zone / family audience activation"
      ContactTarget = "Regional manager, brand manager, sponsorship/CSR manager"
      Confidence = "Medium"
    },
    [pscustomobject]@{
      Festival = $Festival
      Location = $Location
      Region = $Region
      ProspectCategory = "Local media, radio, tourism and hotel partners"
      PackageFit = "Media partner / accommodation / destination partner"
      ContactTarget = "Editor, ad sales, hotel manager, tourism association"
      Confidence = "Medium"
    }
  )

  return $categories
}

$lines = New-Object System.Collections.Generic.List[string]
$lines.Add("# Small Regional Festival Sponsorship Intelligence Report")
$lines.Add("")
$lines.Add("Дата: 2026-06-30")
$lines.Add("")
$lines.Add("## Purpose")
$lines.Add("")
$lines.Add("This report maps at least 30 smaller and regional Bulgarian festivals outside the obvious big-city festival set. The goal is not only to list events, but to reverse-engineer which sponsorship mechanics can transfer into Folk Fusion / Music Media Cluster packages.")
$lines.Add("")
$lines.Add("Important evidence note: many small municipal, village and chitalishte-led festivals do not publish a full sponsor-logo grid online. Where public sponsor names are not visible, this report marks the gap and uses the festival format, location, organizer type and category mechanics to define prospecting hypotheses. These rows should be treated as intelligence leads, not as fully verified sponsor rosters.")
$lines.Add("")
$lines.Add("## Executive Summary")
$lines.Add("")
$lines.Add("- Shortlist built: 30 small/regional festivals in Bulgaria.")
$lines.Add("- Strongest commercial match: food + folklore + local-product festivals with live music/dance and family attendance.")
$lines.Add("- Most repeatable sponsor packages: Brand Zone, Trade Partner, Official Partner, Exclusive Category Partner, Media/Tourism Partner.")
$lines.Add("- Biggest data gap: published sponsor names and named commercial partners are often missing from small festival pages.")
$lines.Add("- Immediate next task: validate organizer contacts and add confirmed sponsors/partners from municipal pages, Facebook event posters and local media articles.")
$lines.Add("")
$lines.Add("## Festival Shortlist")
$lines.Add("")
$lines.Add("| # | Festival | Year | Location | Type | Relevance |")
$lines.Add("|---:|---|---:|---|---|---|")
foreach ($f in $festivals) {
  $lines.Add("| $($f.Priority) | $($f.Festival) | $($f.Year) | $($f.Location) | $($f.Type) | $($f.CommercialRelevance) |")
}
$lines.Add("")
$lines.Add("## Sponsor Package Logic For Folk Fusion")
$lines.Add("")
$lines.Add("### 1. Brand Zone Analysis")
$lines.Add("")
$lines.Add("Regional festivals prove that brand presence does not need a giant production footprint. A small activation can work when it is useful, photo-friendly, tasting-based or tied to the identity of the place. For Folk Fusion this supports compact brand zones for beverage, food, telecom, bank, fuel, insurance, retail, beauty and family products.")
$lines.Add("")
$lines.Add("### 2. Trade Partner Analysis")
$lines.Add("")
$lines.Add("The most natural trade partners in this set are local producers, food vendors, wineries, breweries, farm products, restaurants, hotels, transport and tourism services. Folk Fusion can package these as paid vendor/trade spots, co-branded tasting routes and partner bundles.")
$lines.Add("")
$lines.Add("### 3. Official Partner Analysis")
$lines.Add("")
$lines.Add("For smaller regional events, the official partner role is usually practical: municipality support, stage/logistics support, media support, venue support or a regional business underwriting part of the program. Folk Fusion can use this as a proof point for official partners who want cultural credibility rather than pure reach.")
$lines.Add("")
$lines.Add("### 4. Exclusive Partner Analysis")
$lines.Add("")
$lines.Add("Exclusive rights are easiest to sell by category: exclusive beverage, water, beer, wine, coffee, banking/payment, telecom/connectivity, mobility/fuel, family zone or local-product market. The small-festival pattern suggests that exclusivity should be simple, visible and easy to execute.")
$lines.Add("")
$lines.Add("### 5. Activations That Do Not Fit The Packages")
$lines.Add("")
$lines.Add("Some activations are not a clean sponsorship package: pure municipal patronage, chitalishte-led cultural programming, open vendor markets and local volunteer support. These should become either community partnerships, barter/service partnerships or non-paid cultural allies.")
$lines.Add("")
$lines.Add("### 6. Companies We Should Prospect From This Cluster")
$lines.Add("")
$lines.Add("The cluster points toward five prospect pools: regional producers; national FMCG and beverage brands with sampling budgets; telecom/bank/fuel/retail brands with regional coverage; tourism and hospitality groups; local media and radio. The companion CSV file `41_small_regional_festival_sponsor_prospect_map.csv` converts every festival into these prospect categories.")
$lines.Add("")
$lines.Add("### 7. Lessons For Folk Fusion")
$lines.Add("")
$lines.Add("- Regional identity sells: the sponsor story should connect to place, tradition, food, craft, family and music.")
$lines.Add("- The best small-festival sponsor mechanic is tangible: taste, try, charge phone, take photo, win prize, meet producer, buy local.")
$lines.Add("- Sponsor value should be explained in operational language: footfall, sampling, category exclusivity, local goodwill, photos/video, stage mentions and vendor conversion.")
$lines.Add("- These festivals are a prospecting map: municipalities, organizers and local sponsors can reveal companies already spending around regional culture.")
$lines.Add("")
$lines.Add("## Festival-By-Festival Intelligence")

foreach ($f in $festivals) {
  $lines.Add("")
  $lines.Add("# FESTIVAL $($f.Priority): $($f.Festival)")
  $lines.Add("")
  $lines.Add("## $($f.Location) - $($f.DateOrPeriod)")
  $lines.Add("")
  $lines.Add("Source: $($f.SourceURL)")
  $lines.Add("")
  $lines.Add("### Profile")
  $lines.Add("")
  $lines.Add("- Year checked: $($f.Year)")
  $lines.Add("- Region: $($f.Region)")
  $lines.Add("- Type: $($f.Type)")
  $lines.Add("- Why it qualifies: $($f.WhySmallRegional)")
  $lines.Add("- Source confidence: $($f.SourceConfidence)")
  $lines.Add("- Commercial relevance for Folk Fusion: $($f.CommercialRelevance)")
  $lines.Add("")
  $lines.Add("### 1. Brand Zone Analysis - $($f.Festival)")
  $lines.Add("")
  $lines.Add("A compact Brand Zone can work here if it is tied to tasting, family engagement, local pride or a simple service benefit. The key is not premium production; it is usefulness and visibility in a regional crowd.")
  $lines.Add("")
  $lines.Add("### 2. Trade Partner Analysis - $($f.Festival)")
  $lines.Add("")
  $lines.Add("Most likely trade partners are regional food producers, drink producers, vendors, restaurants, tourism operators and local retail businesses. For Folk Fusion, this supports a trade-partner package around market booths, tasting rights and local-product storytelling.")
  $lines.Add("")
  $lines.Add("### 3. Official Partner Analysis - $($f.Festival)")
  $lines.Add("")
  $lines.Add("The official partner role is likely to sit with municipality, chitalishte, tourism office, regional business sponsors or media. Public sponsor confirmation still needs follow-up through organizer pages, municipal announcements and event posters.")
  $lines.Add("")
  $lines.Add("### 4. Exclusive Partner Analysis - $($f.Festival)")
  $lines.Add("")
  $lines.Add("Best exclusivity categories: beverage, water, beer/wine/spirits where appropriate, coffee, payments, telecom/connectivity, fuel/mobility, family zone, or local-product market.")
  $lines.Add("")
  $lines.Add("### 5. Activations That Do Not Fit The Packages")
  $lines.Add("")
  $lines.Add("Municipal support, chitalishte programming, performer participation and local volunteer infrastructure should not be forced into paid sponsor packages. They are better treated as community, institutional or barter partnerships.")
  $lines.Add("")
  $lines.Add("### 6. Companies We Should Prospect From $($f.Festival)")
  $lines.Add("")
  foreach ($item in (Get-PackageHypothesis -Type $f.Type -Relevance $f.CommercialRelevance)) {
    $lines.Add("- $item")
  }
  $lines.Add("")
  $lines.Add("### 7. Lessons For Folk Fusion - $($f.Festival)")
  $lines.Add("")
  $lines.Add("Use this event as a small-scale proof that sponsors can win through regional authenticity, low-friction sampling, visible category ownership and a clear link to tradition, food, music and local pride.")
}

$lines.Add("")
$lines.Add("## Next Research Tasks")
$lines.Add("")
$lines.Add("1. For each festival, open municipal and organizer pages and capture named organizers, phone numbers and emails.")
$lines.Add("2. Search Facebook event posters and local media photos for sponsor/logo walls.")
$lines.Add("3. Add confirmed sponsor names into the master sponsor database with source URL and confidence.")
$lines.Add("4. Build a contact list for the strongest 50 sponsor prospects from this small/regional cluster.")
$lines.Add("5. Prioritize events geographically close to Folk Fusion and those with food + folklore + music overlap.")

$utf8Bom = New-Object System.Text.UTF8Encoding($true)
[System.IO.File]::WriteAllLines($reportPath, $lines, $utf8Bom)

$prospects = New-Object System.Collections.Generic.List[object]
foreach ($f in $festivals) {
  foreach ($p in (Get-ProspectCategories -Festival $f.Festival -Location $f.Location -Region $f.Region -Type $f.Type)) {
    $prospects.Add($p)
  }
}

$prospects | Export-Csv -Path $prospectsPath -NoTypeInformation -Encoding UTF8

Write-Host "Created report: $reportPath"
Write-Host "Created prospect map: $prospectsPath"
Write-Host "Festival rows: $($festivals.Count)"
Write-Host "Prospect category rows: $($prospects.Count)"
