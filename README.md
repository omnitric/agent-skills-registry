# Agent Skills Registry

Cross-agent skill governance toolchain. Manages the full lifecycle of AI agent skills: scan, register, lock, publish, rollback.

## Architecture

```
incoming/          ← Drop new skills here for review
tools/             ← PowerShell management scripts
registry/
  manifests/       ← Per-skill JSON manifest (risk level, publish targets, hashes)
  locks/           ← skills.lock.json (directory-level SHA256 integrity)
  reports/         ← Scan reports
```

Skill source code lives in [agent-skills](https://github.com/omnitric/agent-skills).

## Lifecycle

```
incoming → Scan-SkillRisk.ps1 → registry → manifest/lock → Publish-Skill.ps1 → agent
                                                                    ↓
                                                          Rollback-Skill.ps1 (if needed)
```

## Tools

| Script | Purpose |
|--------|---------|
| `Scan-SkillRisk.ps1` | Risk assessment for incoming skills (checks for destructive commands, network calls, etc.) |
| `Publish-Skill.ps1` | Publish skill to target agents via junction links (DryRun/Link modes) |
| `Rollback-Skill.ps1` | Remove published junctions and restore previous state |
| `Get-SkillDirectoryHash.ps1` | Compute deterministic SHA256 for a skill directory (for lock verification) |
| `Convert-ExistingSkillToRegistryLink.ps1` | Migrate existing inline skills to registry-managed links |
| `Invoke-ApprovedBulkSkillConversion.ps1` | Batch conversion with approval gate |
| `Restore-ConvertedSkillBackup.ps1` | Restore from pre-conversion backups |

## Rules

- Do not delete or overwrite existing agent roots during migration.
- Do not publish every skill to every agent.
- Do not treat symlink or junction publish layers as sources of truth.
- Every accepted skill needs a manifest and directory-level lock entry.
- Every imported or updated skill must pass diff and scan review before publish.
- High-risk utility skills require explicit manual publish approval.
- Default: `publish_targets` is empty, `allow_implicit_invocation` is false, `update_policy` is manual-only.

## Supported Agents

| Agent | Skill Root |
|-------|-----------|
| Codex | `~/.codex/skills` |
| Gemini CLI | `~/.gemini/config/skills` |
| Antigravity | `~/.gemini/antigravity/global_skills` |
| Claude Code (cc-switch) | `~/.cc-switch/skills` |
| QoderWork | `~/.qoderworkcn/skills` |

## Manifest Schema

```json
{
  "name": "skill-name",
  "registry_path": "registry/skills/skill-name",
  "canonical_source_path": "D:/AgentSkills/registry/skills/skill-name",
  "risk": { "level": "accept", "notes": "..." },
  "publish_targets": ["codex", "gemini"],
  "allow_implicit_invocation": false,
  "update_policy": "manual-only",
  "hashes": { "directory_sha256": "..." }
}
```

## Lock Schema

`registry/locks/skills.lock.json` contains an `entries` array:

```json
{
  "name": "skill-name",
  "registry_path": "registry/skills/skill-name",
  "canonical_source_path": "...",
  "selected_at": "2026-07-21T00:00:00Z",
  "skill_md_sha256": "...",
  "directory_tree_sha256": "...",
  "file_count": 5,
  "total_bytes": 14045,
  "risk_level": "accept",
  "publish_targets": ["codex", "gemini"]
}
```
