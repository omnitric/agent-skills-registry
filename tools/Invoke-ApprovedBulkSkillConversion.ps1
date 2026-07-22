param(
  [Parameter(Mandatory=$true)][string]$ApprovalReportPath,
  [switch]$ConfirmApprovedBulkConversion
)

$ErrorActionPreference = "Stop"
$Base = "D:\AgentSkills"
$ConvertTool = Join-Path $Base "tools\Convert-ExistingSkillToRegistryLink.ps1"
$OutDir = Join-Path $Base "registry\reports\bulk-conversion-logs"

if (-not $ConfirmApprovedBulkConversion) {
  throw "Refusing to run bulk conversion without -ConfirmApprovedBulkConversion. This command moves active skill directories to backups and creates registry junctions."
}
if (-not (Test-Path -LiteralPath $ApprovalReportPath)) {
  throw "Approval report not found: $ApprovalReportPath"
}
if (-not (Test-Path -LiteralPath $ConvertTool)) {
  throw "Convert tool not found: $ConvertTool"
}

$report = Get-Content -LiteralPath $ApprovalReportPath -Raw -Encoding UTF8 | ConvertFrom-Json
$candidates = @($report.candidates)
if ($candidates.Count -eq 0) {
  throw "Approval report contains no candidates."
}

$results = @()
foreach ($c in $candidates) {
  $raw = & $ConvertTool -SkillName $c.skill -TargetAgent $c.target_agent -Mode Convert
  $results += ($raw | ConvertFrom-Json)
}

New-Item -ItemType Directory -Force -Path $OutDir | Out-Null
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$outPath = Join-Path $OutDir "approved-bulk-conversion-$stamp.json"
$out = [pscustomobject]@{
  generated_at = (Get-Date).ToString('s')
  action = 'approved_bulk_skill_conversion'
  approval_report = $ApprovalReportPath
  candidate_count = $candidates.Count
  result_counts = @($results | Group-Object target_state | ForEach-Object { [pscustomobject]@{ state=$_.Name; count=$_.Count } })
  results = $results
}
$out | ConvertTo-Json -Depth 12 | Set-Content -LiteralPath $outPath -Encoding UTF8
$out | Add-Member -NotePropertyName report_path -NotePropertyValue $outPath -Force
$out | ConvertTo-Json -Depth 12
