# Phase 4 Bulk Conversion Approval Required - 2026-07-07

## Why approval is required

This step would move active skill directories into backups and replace them with registry junctions across several live roots. Dry-run proved the candidates are hash-identical, but the operation still changes active roots.

## Candidates

- [codex] chart-visualization: D:\CodexHome\.codex\skills\chart-visualization -> backup D:\AgentSkills\backups\converted-existing-skills\codex\chart-visualization-20260707-214035
- [codex] literature-review: D:\CodexHome\.codex\skills\literature-review -> backup D:\AgentSkills\backups\converted-existing-skills\codex\literature-review-20260707-214035
- [codex] rebuttal-writing: D:\CodexHome\.codex\skills\rebuttal-writing -> backup D:\AgentSkills\backups\converted-existing-skills\codex\rebuttal-writing-20260707-214035
- [codex] related-work-writing: D:\CodexHome\.codex\skills\related-work-writing -> backup D:\AgentSkills\backups\converted-existing-skills\codex\related-work-writing-20260707-214035
- [gemini] chart-visualization: C:\Users\red kite\.gemini\config\skills\chart-visualization -> backup D:\AgentSkills\backups\converted-existing-skills\gemini\chart-visualization-20260707-214035
- [gemini] yyh211-deep-reading-analyst: C:\Users\red kite\.gemini\config\skills\yyh211-deep-reading-analyst -> backup D:\AgentSkills\backups\converted-existing-skills\gemini\yyh211-deep-reading-analyst-20260707-214036
- [gemini] literature-review: C:\Users\red kite\.gemini\config\skills\literature-review -> backup D:\AgentSkills\backups\converted-existing-skills\gemini\literature-review-20260707-214036
- [gemini] rebuttal-writing: C:\Users\red kite\.gemini\config\skills\rebuttal-writing -> backup D:\AgentSkills\backups\converted-existing-skills\gemini\rebuttal-writing-20260707-214036
- [gemini] related-work-writing: C:\Users\red kite\.gemini\config\skills\related-work-writing -> backup D:\AgentSkills\backups\converted-existing-skills\gemini\related-work-writing-20260707-214036
- [cc-switch] chart-visualization: C:\Users\red kite\.cc-switch\skills\chart-visualization -> backup D:\AgentSkills\backups\converted-existing-skills\cc-switch\chart-visualization-20260707-214036
- [cc-switch] yyh211-deep-reading-analyst: C:\Users\red kite\.cc-switch\skills\yyh211-deep-reading-analyst -> backup D:\AgentSkills\backups\converted-existing-skills\cc-switch\yyh211-deep-reading-analyst-20260707-214036
- [cc-switch] literature-review: C:\Users\red kite\.cc-switch\skills\literature-review -> backup D:\AgentSkills\backups\converted-existing-skills\cc-switch\literature-review-20260707-214036
- [cc-switch] rebuttal-writing: C:\Users\red kite\.cc-switch\skills\rebuttal-writing -> backup D:\AgentSkills\backups\converted-existing-skills\cc-switch\rebuttal-writing-20260707-214036
- [cc-switch] related-work-writing: C:\Users\red kite\.cc-switch\skills\related-work-writing -> backup D:\AgentSkills\backups\converted-existing-skills\cc-switch\related-work-writing-20260707-214036
- [agents] chart-visualization: C:\Users\red kite\.agents\skills\chart-visualization -> backup D:\AgentSkills\backups\converted-existing-skills\agents\chart-visualization-20260707-214036
- [agents] yyh211-deep-reading-analyst: C:\Users\red kite\.agents\skills\yyh211-deep-reading-analyst -> backup D:\AgentSkills\backups\converted-existing-skills\agents\yyh211-deep-reading-analyst-20260707-214036
- [agents] literature-review: C:\Users\red kite\.agents\skills\literature-review -> backup D:\AgentSkills\backups\converted-existing-skills\agents\literature-review-20260707-214036
- [agents] rebuttal-writing: C:\Users\red kite\.agents\skills\rebuttal-writing -> backup D:\AgentSkills\backups\converted-existing-skills\agents\rebuttal-writing-20260707-214037
- [agents] related-work-writing: C:\Users\red kite\.agents\skills\related-work-writing -> backup D:\AgentSkills\backups\converted-existing-skills\agents\related-work-writing-20260707-214037

## Already registry-controlled

- [antigravity] chart-visualization: C:\Users\red kite\.gemini\antigravity\global_skills\chart-visualization
- [antigravity] literature-review: C:\Users\red kite\.gemini\antigravity\global_skills\literature-review
- [antigravity] rebuttal-writing: C:\Users\red kite\.gemini\antigravity\global_skills\rebuttal-writing
- [antigravity] related-work-writing: C:\Users\red kite\.gemini\antigravity\global_skills\related-work-writing

## Blocked and not touched

- [codex] yyh211-deep-reading-analyst: blocked_existing_reparse_point - D:\CodexHome\.codex\skills\yyh211-deep-reading-analyst
- [user-codex] chart-visualization: blocked_existing_reparse_point - C:\Users\red kite\.codex\skills\chart-visualization
- [user-codex] yyh211-deep-reading-analyst: blocked_existing_reparse_point - C:\Users\red kite\.codex\skills\yyh211-deep-reading-analyst
- [user-codex] literature-review: blocked_existing_reparse_point - C:\Users\red kite\.codex\skills\literature-review
- [user-codex] rebuttal-writing: blocked_existing_reparse_point - C:\Users\red kite\.codex\skills\rebuttal-writing
- [user-codex] related-work-writing: blocked_existing_reparse_point - C:\Users\red kite\.codex\skills\related-work-writing
- [antigravity] yyh211-deep-reading-analyst: blocked_existing_reparse_point - C:\Users\red kite\.gemini\antigravity\global_skills\yyh211-deep-reading-analyst

## Safety rules

- Only convert entries with target_state=staged_existing_identical from the dry-run report.
- Before each conversion, re-check registry hash equals lock and target hash equals lock.
- Move the existing directory to D:\AgentSkills\backups\converted-existing-skills before creating a junction.
- If junction creation or hash verification fails, restore that directory from backup.
- Do not touch blocked_existing_reparse_point entries.
- Do not touch Nature skills, review_required skills, or nature-academic-search.
