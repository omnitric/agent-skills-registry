param(
  [Parameter(Mandatory=$true)][string]$SkillName,
  [Parameter(Mandatory=$true)][ValidateSet('codex','gemini','antigravity','cc-switch','agents','user-codex')][string]$TargetAgent,
  [Parameter(Mandatory=$true)][ValidateSet('DryRun','Convert')][string]$Mode
)

$ErrorActionPreference = "Stop"
$Base = "D:\AgentSkills"
$RegistrySkills = Join-Path $Base "registry\skills"
$ManifestDir = Join-Path $Base "registry\manifests"
$LockPath = Join-Path $Base "registry\locks\skills.lock.json"
$LogDir = Join-Path $Base "registry\reports\convert-logs"
$BackupRoot = Join-Path $Base "backups\converted-existing-skills"
$HashTool = Join-Path $Base "tools\Get-SkillDirectoryHash.ps1"

$TargetRoots = @{
  codex = "D:\CodexHome\.codex\skills"
  gemini = "C:\Users\red kite\.gemini\config\skills"
  antigravity = "C:\Users\red kite\.gemini\antigravity\global_skills"
  'cc-switch' = "C:\Users\red kite\.cc-switch\skills"
  agents = "C:\Users\red kite\.agents\skills"
  'user-codex' = "C:\Users\red kite\.codex\skills"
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
    [string]$BackupPath = $null
  )
  [ordered]@{
    logged_at = (Get-Date).ToString('s')
    phase = 'Phase 4 convert existing identical copy to registry junction'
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
    backup_path = $BackupPath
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
$TargetPath = Join-Path $TargetRoot $SkillName
$LockedHash = $null
$RegistryHash = $null

if (-not $TargetRoot) { Write-LogAndExit (New-Result -State 'blocked_policy' -Action 'blocked' -Reason 'Target agent is not in allowlist.') }
foreach ($p in @($RegistryPath,$ManifestPath,$LockPath,$HashTool)) {
  if (-not (Test-Path -LiteralPath $p)) { Write-LogAndExit (New-Result -State 'blocked_policy' -Action 'blocked' -Reason "Required path missing: $p") }
}

$Manifest = Get-Content -LiteralPath $ManifestPath -Raw -Encoding UTF8 | ConvertFrom-Json
$Lock = Get-Content -LiteralPath $LockPath -Raw -Encoding UTF8 | ConvertFrom-Json
$Entry = $Lock.entries | Where-Object { $_.name -eq $SkillName } | Select-Object -First 1
if (-not $Entry) { Write-LogAndExit (New-Result -State 'blocked_policy' -Action 'blocked' -Reason 'lock entry does not exist.') }
$LockedHash = $Entry.directory_tree_sha256
$RegistryHash = (& $HashTool -SkillPath $RegistryPath | ConvertFrom-Json).directory_tree_sha256
if ($RegistryHash -ne $LockedHash) { Write-LogAndExit (New-Result -State 'blocked_policy' -Action 'blocked' -Reason 'registry hash does not match lock.') }

$riskLevel = $Manifest.risk.level
if ($riskLevel -ne 'accept') { Write-LogAndExit (New-Result -State 'blocked_policy' -Action 'blocked' -Reason "manifest risk level is '$riskLevel', not accept.") }
if (-not (Test-Path -LiteralPath $TargetPath)) { Write-LogAndExit (New-Result -State 'blocked_missing_target' -Action 'blocked' -Reason 'Target does not exist; use Publish-Skill Link for missing targets.') }

$item = Get-Item -LiteralPath $TargetPath -Force
$isLink = ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) -ne 0
if ($isLink) {
  $targetHash = (& $HashTool -SkillPath $TargetPath | ConvertFrom-Json).directory_tree_sha256
  $isRegistry = [string]$item.Target -like 'D:\AgentSkills\registry\skills*'
  if ($isRegistry -and $targetHash -eq $LockedHash) {
    Write-LogAndExit (New-Result -State 'verified_existing_registry_link' -Action 'no_change' -Reason 'Target is already a registry-controlled link with matching hash.' -HashMatch $true -RegistryControlled $true -LinkCreatedByRegistry $true -TargetHash $targetHash)
  }
  Write-LogAndExit (New-Result -State 'blocked_existing_reparse_point' -Action 'blocked' -Reason 'Target is a reparse point but not a verified registry link.')
}

$TargetHash = (& $HashTool -SkillPath $TargetPath | ConvertFrom-Json).directory_tree_sha256
if ($TargetHash -ne $LockedHash) {
  Write-LogAndExit (New-Result -State 'blocked_hash_mismatch' -Action 'blocked' -Reason 'Target exists but hash differs; refusing to convert.' -HashMatch $false -RegistryControlled $false -TargetHash $TargetHash)
}

$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$BackupPath = Join-Path $BackupRoot (Join-Path $TargetAgent "$SkillName-$stamp")
if ($Mode -eq 'DryRun') {
  Write-LogAndExit (New-Result -State 'staged_existing_identical' -Action 'would_move_to_backup_and_create_junction' -Reason 'Target exists as an identical normal directory; Convert mode would move it to backup and create a registry junction.' -HashMatch $true -RegistryControlled $false -TargetHash $TargetHash -BackupPath $BackupPath)
}

New-Item -ItemType Directory -Force -Path (Split-Path -Parent $BackupPath) | Out-Null
Move-Item -LiteralPath $TargetPath -Destination $BackupPath
try {
  New-Item -ItemType Junction -Path $TargetPath -Target $RegistryPath | Out-Null
  $AfterHash = (& $HashTool -SkillPath $TargetPath | ConvertFrom-Json).directory_tree_sha256
  if ($AfterHash -ne $LockedHash) { throw "Created junction hash does not match lock." }
} catch {
  if (Test-Path -LiteralPath $TargetPath) { [System.IO.Directory]::Delete($TargetPath, $false) }
  Move-Item -LiteralPath $BackupPath -Destination $TargetPath
  Write-LogAndExit (New-Result -State 'rolled_back_after_failure' -Action 'rollback_restore_backup' -Reason $_.Exception.Message -HashMatch $false -RegistryControlled $false -TargetHash $TargetHash -BackupPath $BackupPath)
}

Write-LogAndExit (New-Result -State 'converted_to_registry_link' -Action 'move_backup_create_junction' -Reason 'Moved identical existing directory to backup and created registry junction.' -HashMatch $true -RegistryControlled $true -LinkCreatedByRegistry $true -TargetHash $AfterHash -BackupPath $BackupPath)
