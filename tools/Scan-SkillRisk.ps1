param(
  [Parameter(Mandatory=$true)][string]$SkillPath
)
$ErrorActionPreference = "Stop"
$scriptExtensions = @('.ps1','.bat','.cmd','.py','.js','.ts','.mjs','.sh','.rb','.pl')
$scripts = Get-ChildItem -LiteralPath $SkillPath -File -Recurse -Force -ErrorAction SilentlyContinue | Where-Object { $scriptExtensions -contains $_.Extension.ToLowerInvariant() }
$keywords = 'Invoke-WebRequest|curl|wget|requests|fetch\(|axios|Remove-Item|\brm\b|rmdir|\bdel\b|git reset|Start-Process|subprocess|os\.system|eval\(|token|secret|password|api_key'
$hits = @()
foreach ($s in $scripts) {
  $matches = Select-String -LiteralPath $s.FullName -Pattern $keywords -AllMatches -ErrorAction SilentlyContinue
  foreach ($m in $matches) {
    $hits += [pscustomobject]@{ file=$s.FullName.Substring($SkillPath.Length).TrimStart([char]'\').Replace('\','/'); line=$m.LineNumber; text=$m.Line.Trim() }
  }
}
[pscustomobject]@{
  path = $SkillPath
  script_file_count = ($scripts | Measure-Object).Count
  script_files = @($scripts | ForEach-Object { $_.FullName.Substring($SkillPath.Length).TrimStart([char]'\').Replace('\','/') })
  keyword_hit_count = ($hits | Measure-Object).Count
  keyword_hits = $hits
  disposition = if (($scripts | Measure-Object).Count -gt 0 -or ($hits | Measure-Object).Count -gt 0) { 'review_required' } else { 'accept' }
} | ConvertTo-Json -Depth 6
