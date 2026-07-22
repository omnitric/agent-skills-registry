# Phase 4 Simple Publication Plan - 2026-07-07

## Goal

Make skill management simple: one registry, one lock file, one safe publish path.

## Recommended next step

Do not migrate every active root now. First pick one target root and one low-risk skill, then perform a no-overwrite link only when the target is absent or already identical.

Recommended first target:

- Target root: Codex sandbox first, then Codex real root only if the dry run says identical or absent.
- Skill: `yyh211-deep-reading-analyst` or `chart-visualization`.

## Rule

No repeated manual review is needed for already accepted, no-script or already-reviewed skills when only doing dry-run or sandbox link tests.

Manual review is still required before:

- overwriting an existing live skill directory
- deleting or replacing anything in active roots
- publishing script-bearing or credential/network-facing packages to live roots
- converting `nature-academic-search` from external-tool candidate into a runnable MCP/tool setup

## Minimal operating model

1. Registry is canonical.
2. Lock file proves content identity.
3. Manifests record review and publication intent.
4. Publish tool only supports dry-run and link.
5. Rollback tool only removes registry-created links.
6. Live roots are changed one skill at a time.

## Next command class

Run dry-run publication checks for a small allowlist, then publish only missing/identical targets.

Suggested allowlist for the next pass:

- chart-visualization
- yyh211-deep-reading-analyst
- literature-review
- rebuttal-writing
- related-work-writing

Keep these unpublished for now:

- all broad Nature skills until their trigger behavior is intentionally accepted in each target agent
- k-dense-ai-scientific-critical-thinking until external API/script concerns are resolved
- nature-academic-search permanently outside normal skill registry unless rebuilt as a separate MCP/tool package
