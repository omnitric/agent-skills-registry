# Phase 4 Current Status - 2026-07-07

## Conclusion

Low-risk allowlist publication has started. The central registry remains canonical, and Antigravity now has four registry-controlled junctions for skills that were missing before publication.

## Verified

- Registry skill count: 14
- Registry hash mismatches: 0
- Non-empty manifest publish_targets: 0
- Antigravity registry-controlled links: 4

## Antigravity registry-controlled links

- chart-visualization -> D:\AgentSkills\registry\skills\chart-visualization
- literature-review -> D:\AgentSkills\registry\skills\literature-review
- rebuttal-writing -> D:\AgentSkills\registry\skills\rebuttal-writing
- related-work-writing -> D:\AgentSkills\registry\skills\related-work-writing

## Dry-run findings

- Codex, Gemini, and cc-switch already had the five low-risk allowlist skills with identical hashes, so no link was created there.
- Antigravity was missing four of the five allowlist skills; those four were linked to the registry and verified.

## Still not migrated

- Existing identical directories in Codex, Gemini, cc-switch, `.agents`, and user `.codex` are audited but not registry-controlled links.
- Nature skills remain registry-managed but unpublished.
- `k-dense-ai-scientific-critical-thinking` remains review-required and unpublished.
- `nature-academic-search` remains outside normal registry import as an external-tool/MCP candidate.
