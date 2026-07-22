param(
  [Parameter(Mandatory=$true)][string]$SkillName,
  [Parameter(Mandatory=$true)][ValidateSet('codex','gemini','antigravity','cc-switch','agents','user-codex')][string]$TargetAgent,
  [Parameter(Mandatory=$true)][string]$BackupPath,
  [Parameter(Mandatory=$true)][ValidateSet('DryRun','Restore')][string]$Mode
)

$ErrorActionPreference = "Stop"
$Base = "D:\AgentSkills"
$LogDir = Join-Path $Base "registry\reports\restore-logs"
$HashTool = Join-Path $Base "tools\Get-SkillDirectoryHash.ps1"
$TargetRoots = @{
  codex = "D:\CodexHome\.codex\skills"
  gemini = "C:\Users\red kite\.gemini\config\skills"
  antigravity = "C:\Users\red kite\.gemini\antigravity\global_skills"
  'cc-switch' = "C:\Users\red kite\.cc-switch\skills"
  agents = "C:\Users\red kite\.agents\skills"
  'user-codex' = "C:\Users\red kite\.codex\skills"
}

function Write-Result {
  param([object]$Result)
  New-Item -ItemType Directory -Force -Path $LogDir | Out-Null
  $stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
  $logPath = Join-Path $LogDir "$SkillName-$TargetAgent-$Mode-$stamp.json"
  $Result | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath $logPath -Encoding UTF8
  $Result | Add-Member -NotePropertyName log_path -NotePropertyValue $logPath -Force
  $Result | ConvertTo-Json -Depth 8
}

$TargetRoot = $TargetRoots[$TargetAgent]
if (-not $TargetRoot) { throw "Target agent is not in allowlist." }
$TargetPath = Join-Path $TargetRoot $SkillName
if (-not (Test-Path -LiteralPath $BackupPath)) { throw "Backup path not found: $BackupPath" }
if (-not (Test-Path -LiteralPath $TargetPath)) { throw "Target path not found: $TargetPath" }

$item = Get-Item -LiteralPath $TargetPath -Force
$isLink = ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) -ne 0
$isRegistry = $isLink -and ([string]$item.Target -like 'D:\AgentSkills\registry\skills*')
if (-not $isRegistry) { throw "Refusing to restore: target is not a registry-controlled reparse point." }

$backupHash = (& $HashTool -SkillPath $BackupPath | ConvertFrom-Json).directory_tree_sha256
$targetHash = (& $HashTool -SkillPath $TargetPath | ConvertFrom-Json).directory_tree_sha256
$result = [pscustomobject]@{
  generated_at = (Get-Date).ToString('s')
  action = if ($Mode -eq 'DryRun') { 'would_restore_converted_backup' } else { 'restore_converted_backup' }
  skill = $SkillName
  target_agent = $TargetAgent
  target_path = $TargetPath
  backup_path = $BackupPath
  target_hash = $targetHash
  backup_hash = $backupHash
  target_is_registry_link = $isRegistry
  restored = $false
}

if ($Mode -eq 'DryRun') {
  Write-Result $result
  exit 0
}

[System.IO.Directory]::Delete($TargetPath, $false)
Move-Item -LiteralPath $BackupPath -Destination $TargetPath
$result.restored = $true
Write-Result $result
