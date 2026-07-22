# Phase 4 Bulk Conversion Runbook - 2026-07-07

## Status

Bulk conversion is prepared but not executed.

The dry-run candidate list is:

- `D:\AgentSkills\registry\reports\phase4-bulk-conversion-approval-required-2026-07-07.json`

The guarded execution wrapper is:

- `D:\AgentSkills\tools\Invoke-ApprovedBulkSkillConversion.ps1`

The per-skill conversion tool is:

- `D:\AgentSkills\tools\Convert-ExistingSkillToRegistryLink.ps1`

The restore helper is:

- `D:\AgentSkills\tools\Restore-ConvertedSkillBackup.ps1`

## Execution boundary

The guarded wrapper refuses to run unless called with `-ConfirmApprovedBulkConversion`.

It reads only the approved candidate list from the approval report. It does not convert blocked entries, Nature skills, review-required skills, or external-tool candidates.

## What conversion does

For each candidate, the per-skill tool revalidates:

- registry path exists
- manifest exists
- lock entry exists
- registry hash equals lock hash
- target exists
- target is a normal directory, not a reparse point
- target hash equals lock hash
- manifest risk level is `accept`

Then it moves the active target directory to:

- `D:\AgentSkills\backups\converted-existing-skills\<target-agent>\<skill>-<timestamp>`

Then it creates a junction at the original target path pointing to:

- `D:\AgentSkills\registry\skills\<skill>`

Then it verifies the junction hash equals the lock hash.

If junction creation or verification fails, it removes the failed junction and restores the original directory from backup.

## Restore boundary

`Restore-ConvertedSkillBackup.ps1` refuses to restore unless the current target is a registry-controlled reparse point. It then removes the junction and moves the selected backup back to the original target path.

## Required user approval

Before execution, the user must explicitly approve the live-root conversion because it moves active directories across multiple agent roots.

Accepted approval phrase:

`批准执行这 19 个目录转换`
