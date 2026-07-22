param(
  [Parameter(Mandatory=$true)][string]$SkillPath
)
$ErrorActionPreference = "Stop"
$sha = [System.Security.Cryptography.SHA256]::Create()
$files = Get-ChildItem -LiteralPath $SkillPath -File -Recurse -Force | Sort-Object FullName
$sb = [System.Text.StringBuilder]::new()
foreach ($f in $files) {
  $rel = $f.FullName.Substring($SkillPath.Length).TrimStart([char]'\').Replace('\','/')
  $bytes = [System.IO.File]::ReadAllBytes($f.FullName)
  $hash = [System.BitConverter]::ToString($sha.ComputeHash($bytes)).Replace('-','').ToLowerInvariant()
  [void]$sb.Append($rel); [void]$sb.Append('|'); [void]$sb.Append($f.Length); [void]$sb.Append('|'); [void]$sb.Append($hash); [void]$sb.Append("`n")
}
$treeBytes = [System.Text.Encoding]::UTF8.GetBytes($sb.ToString())
[pscustomobject]@{
  path = $SkillPath
  directory_tree_sha256 = [System.BitConverter]::ToString($sha.ComputeHash($treeBytes)).Replace('-','').ToLowerInvariant()
  file_count = ($files | Measure-Object).Count
  total_bytes = ($files | Measure-Object Length -Sum).Sum
} | ConvertTo-Json -Depth 4
