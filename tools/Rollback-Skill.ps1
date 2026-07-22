param(
  [Parameter(Mandatory=$true)][string]$SkillName,
  [Parameter(Mandatory=$true)][ValidateSet('codex','codex-sandbox','gemini','antigravity','cc-switch')][string]$TargetAgent,
  [Parameter(Mandatory=$true)][ValidateSet('DryRun','RemoveLink')][string]$Mode
)

$ErrorActionPreference = "Stop"
$Base = "D:\AgentSkills"
$TargetRoots = @{
  codex = "D:\CodexHome\.codex\skills"
  'codex-sandbox' = "D:\AgentSkills\publish\codex-sandbox"
  gemini = "C:\Users\red kite\.gemini\config\skills"
  antigravity = "C:\Users\red kite\.gemini\antigravity\global_skills"
  'cc-switch' = "C:\Users\red kite\.cc-switch\skills"
}
$ManifestPath = Join-Path $Base "registry\manifests\$SkillName.json"
$RegistryPath = Join-Path $Base "registry\skills\$SkillName"
$LogDir = Join-Path $Base "registry\reports\publish-logs"
$TargetRoot = $TargetRoots[$TargetAgent]
if (-not $TargetRoot) { throw "Target agent is not in allowlist." }
$TargetPath = Join-Path $TargetRoot $SkillName

function Emit-Result {
  param([object]$Result)
  New-Item -ItemType Directory -Force -Path $LogDir | Out-Null
  $stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
  $logPath = Join-Path $LogDir "$SkillName-$TargetAgent-rollback-$Mode-$stamp.json"
  $Result | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath $logPath -Encoding UTF8
  $Result['log_path'] = $logPath
  $Result | ConvertTo-Json -Depth 8
  exit 0
}

if (-not (Test-Path -LiteralPath $ManifestPath)) {
  Emit-Result ([ordered]@{ logged_at=(Get-Date).ToString('s'); skill=$SkillName; target_agent=$TargetAgent; mode=$Mode; target_path=$TargetPath; action='blocked'; result='blocked_policy'; reason='manifest does not exist' })
}
$Manifest = Get-Content -LiteralPath $ManifestPath -Raw -Encoding UTF8 | ConvertFrom-Json
$Status = $Manifest.publish_status.$TargetAgent
if (-not $Status -or -not $Status.registry_controlled -or -not $Status.link_created_by_registry) {
  Emit-Result ([ordered]@{ logged_at=(Get-Date).ToString('s'); skill=$SkillName; target_agent=$TargetAgent; mode=$Mode; target_path=$TargetPath; action='no_change'; result='blocked_not_registry_controlled'; reason='Target is not recorded as a registry-created link. Refusing to remove anything.' })
}
if (-not (Test-Path -LiteralPath $TargetPath)) {
  Emit-Result ([ordered]@{ logged_at=(Get-Date).ToString('s'); skill=$SkillName; target_agent=$TargetAgent; mode=$Mode; target_path=$TargetPath; action='no_change'; result='already_absent'; reason='Target path does not exist.' })
}
$Item = Get-Item -LiteralPath $TargetPath -Force
if ($Item.LinkType -ne 'Junction' -and $Item.LinkType -ne 'SymbolicLink') {
  Emit-Result ([ordered]@{ logged_at=(Get-Date).ToString('s'); skill=$SkillName; target_agent=$TargetAgent; mode=$Mode; target_path=$TargetPath; action='blocked'; result='blocked_physical_directory'; reason='Target exists but is not a Junction or SymbolicLink.' })
}
$ActualTarget = ($Item.Target -join '; ')
if ($ActualTarget -ne $RegistryPath) {
  Emit-Result ([ordered]@{ logged_at=(Get-Date).ToString('s'); skill=$SkillName; target_agent=$TargetAgent; mode=$Mode; target_path=$TargetPath; action='blocked'; result='blocked_unexpected_link_target'; expected_target=$RegistryPath; actual_target=$ActualTarget })
}
if ($Mode -eq 'DryRun') {
  Emit-Result ([ordered]@{ logged_at=(Get-Date).ToString('s'); skill=$SkillName; target_agent=$TargetAgent; mode=$Mode; target_path=$TargetPath; action='would_remove_link'; result='dry_run_only'; registry_controlled=$true; link_created_by_registry=$true })
}
[System.IO.Directory]::Delete($TargetPath, $false)
Emit-Result ([ordered]@{ logged_at=(Get-Date).ToString('s'); skill=$SkillName; target_agent=$TargetAgent; mode=$Mode; target_path=$TargetPath; action='remove_link'; result='rolled_back'; registry_controlled=$true; link_created_by_registry=$true })


