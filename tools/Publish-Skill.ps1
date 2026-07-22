param(
  [Parameter(Mandatory=$true)][string]$SkillName,
  [Parameter(Mandatory=$true)][ValidateSet('codex','codex-sandbox','gemini','antigravity','cc-switch')][string]$TargetAgent,
  [Parameter(Mandatory=$true)][ValidateSet('DryRun','Link')][string]$Mode
)

$ErrorActionPreference = "Stop"
$Base = "D:\AgentSkills"
$RegistrySkills = Join-Path $Base "registry\skills"
$ManifestDir = Join-Path $Base "registry\manifests"
$LockPath = Join-Path $Base "registry\locks\skills.lock.json"
$LogDir = Join-Path $Base "registry\reports\publish-logs"
$DiffDir = Join-Path $Base "registry\reports\diffs"
$HashTool = Join-Path $Base "tools\Get-SkillDirectoryHash.ps1"

$TargetRoots = @{
  codex = "D:\CodexHome\.codex\skills"
  'codex-sandbox' = "D:\AgentSkills\publish\codex-sandbox"
  gemini = "C:\Users\red kite\.gemini\config\skills"
  antigravity = "C:\Users\red kite\.gemini\antigravity\global_skills"
  'cc-switch' = "C:\Users\red kite\.cc-switch\skills"
}

function New-Result {
  param(
    [string]$State,
    [string]$Action,
    [string]$Reason,
    [bool]$HashMatch = $false,
    [bool]$RegistryControlled = $false,
    [bool]$LinkCreatedByRegistry = $false,
    [string]$TargetHash = $null,
    [string]$DiffReport = $null
  )
  [ordered]@{
    logged_at = (Get-Date).ToString('s')
    phase = 'Phase 2C safe publish'
    skill = $SkillName
    target_agent = $TargetAgent
    mode = $Mode
    registry_path = $RegistryPath
    target_root = $TargetRoot
    target_path = $TargetPath
    locked_hash = $LockedHash
    registry_hash = $RegistryHash
    target_hash = $TargetHash
    hash_match = $HashMatch
    target_state = $State
    action = $Action
    reason = $Reason
    registry_controlled = $RegistryControlled
    link_created_by_registry = $LinkCreatedByRegistry
    diff_report = $DiffReport
  }
}

function Write-LogAndExit {
  param([object]$Result)
  New-Item -ItemType Directory -Force -Path $LogDir | Out-Null
  $stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
  $logPath = Join-Path $LogDir "$SkillName-$TargetAgent-$Mode-$stamp.json"
  $Result | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath $logPath -Encoding UTF8
  $Result['log_path'] = $logPath
  $Result | ConvertTo-Json -Depth 8
  exit 0
}

$TargetRoot = $TargetRoots[$TargetAgent]
$RegistryPath = Join-Path $RegistrySkills $SkillName
$ManifestPath = Join-Path $ManifestDir "$SkillName.json"
$LockedHash = $null
$RegistryHash = $null

$TargetPath = $null
if (-not $TargetRoot) {
  Write-LogAndExit (New-Result -State 'blocked_policy' -Action 'blocked' -Reason 'Target agent is not in allowlist.')
}
$TargetPath = Join-Path $TargetRoot $SkillName

foreach ($blocked in @('staging','archive','backups','reports')) {
  if ($TargetPath -like "D:\AgentSkills\$blocked*") {
    Write-LogAndExit (New-Result -State 'blocked_policy' -Action 'blocked' -Reason 'Target path points inside a non-publish area.')
  }
}

if (-not (Test-Path -LiteralPath $RegistryPath)) {
  Write-LogAndExit (New-Result -State 'blocked_policy' -Action 'blocked' -Reason 'registry\skills entry does not exist.')
}
if (-not (Test-Path -LiteralPath $ManifestPath)) {
  Write-LogAndExit (New-Result -State 'blocked_policy' -Action 'blocked' -Reason 'manifest does not exist.')
}
if (-not (Test-Path -LiteralPath $LockPath)) {
  Write-LogAndExit (New-Result -State 'blocked_policy' -Action 'blocked' -Reason 'skills.lock.json does not exist.')
}
if (-not (Test-Path -LiteralPath $HashTool)) {
  Write-LogAndExit (New-Result -State 'blocked_policy' -Action 'blocked' -Reason 'hash tool does not exist.')
}

$Manifest = Get-Content -LiteralPath $ManifestPath -Raw -Encoding UTF8 | ConvertFrom-Json
$Lock = Get-Content -LiteralPath $LockPath -Raw -Encoding UTF8 | ConvertFrom-Json
$Entry = $Lock.entries | Where-Object { $_.name -eq $SkillName } | Select-Object -First 1
if (-not $Entry) {
  Write-LogAndExit (New-Result -State 'blocked_policy' -Action 'blocked' -Reason 'lock entry does not exist.')
}

$LockedHash = $Entry.directory_tree_sha256
$RegistryHash = (& $HashTool -SkillPath $RegistryPath | ConvertFrom-Json).directory_tree_sha256
if ($RegistryHash -ne $LockedHash) {
  Write-LogAndExit (New-Result -State 'blocked_policy' -Action 'blocked' -Reason 'registry hash does not match lock.')
}

$riskLevel = $Manifest.risk.level
if ($riskLevel -ne 'accept') {
  Write-LogAndExit (New-Result -State 'blocked_policy' -Action 'blocked' -Reason "manifest risk level is '$riskLevel', not accept.")
}

$targets = @($Manifest.publish_targets)
if ($targets -notcontains $TargetAgent) {
  Write-LogAndExit (New-Result -State 'blocked_policy' -Action 'blocked' -Reason 'manifest.publish_targets does not include target agent.')
}

$scanPath = Join-Path $Base "registry\reports\scans\$SkillName-scan-2026-07-07.json"
if (Test-Path -LiteralPath $scanPath) {
  $scan = Get-Content -LiteralPath $scanPath -Raw -Encoding UTF8 | ConvertFrom-Json
  if ($scan.disposition -ne 'accept' -and -not ($Manifest.manual_review.decision -eq 'accept')) {
    Write-LogAndExit (New-Result -State 'blocked_policy' -Action 'blocked' -Reason 'latest scan/manual review is not accept.')
  }
}

if (Test-Path -LiteralPath $TargetPath) {
  try {
    $TargetHash = (& $HashTool -SkillPath $TargetPath | ConvertFrom-Json).directory_tree_sha256
  } catch {
    Write-LogAndExit (New-Result -State 'blocked_unreadable_target' -Action 'blocked' -Reason $_.Exception.Message)
  }
  if ($TargetHash -eq $LockedHash) {
    Write-LogAndExit (New-Result -State 'verified_existing_identical' -Action 'no_change' -Reason 'Target exists and has identical directory hash; no registry link was created.' -HashMatch $true -RegistryControlled $false -LinkCreatedByRegistry $false -TargetHash $TargetHash)
  }

  New-Item -ItemType Directory -Force -Path $DiffDir | Out-Null
  $stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
  $diffPath = Join-Path $DiffDir "$SkillName-$TargetAgent-hash-mismatch-$stamp.json"
  [ordered]@{
    skill = $SkillName
    target_agent = $TargetAgent
    registry_path = $RegistryPath
    target_path = $TargetPath
    locked_hash = $LockedHash
    registry_hash = $RegistryHash
    target_hash = $TargetHash
    note = 'Target exists but differs. Manual diff required. No overwrite was performed.'
  } | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath $diffPath -Encoding UTF8
  Write-LogAndExit (New-Result -State 'blocked_hash_mismatch' -Action 'blocked' -Reason 'Target exists but hash differs; refusing to overwrite.' -HashMatch $false -RegistryControlled $false -LinkCreatedByRegistry $false -TargetHash $TargetHash -DiffReport $diffPath)
}

if ($Mode -eq 'DryRun') {
  Write-LogAndExit (New-Result -State 'staged' -Action 'would_create_junction' -Reason 'Target does not exist; Link mode would create a per-skill Junction.' -HashMatch $true -RegistryControlled $false -LinkCreatedByRegistry $false)
}

New-Item -ItemType Directory -Force -Path $TargetRoot | Out-Null
New-Item -ItemType Junction -Path $TargetPath -Target $RegistryPath | Out-Null
$TargetHashAfter = (& $HashTool -SkillPath $TargetPath | ConvertFrom-Json).directory_tree_sha256
if ($TargetHashAfter -ne $LockedHash) {
  Write-LogAndExit (New-Result -State 'blocked_policy' -Action 'created_but_hash_failed' -Reason 'Junction was created but target hash does not match lock; manual rollback required.' -HashMatch $false -RegistryControlled $true -LinkCreatedByRegistry $true -TargetHash $TargetHashAfter)
}
Write-LogAndExit (New-Result -State 'linked_published' -Action 'create_junction' -Reason 'Created per-skill Junction from target agent root to registry skill.' -HashMatch $true -RegistryControlled $true -LinkCreatedByRegistry $true -TargetHash $TargetHashAfter)


