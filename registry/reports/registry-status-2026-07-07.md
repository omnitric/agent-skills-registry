# AgentSkills Registry Status - 2026-07-07

## Current conclusion

Phase 3 revalidation passed with no active publication.

The central registry now contains 14 managed skills, with matching registry manifests and lock entries. The registry is a trusted source layer, but it has not taken control of any live agent skill root yet.

## Verified facts

- Registry skills: 14
- Registry manifests: 14
- Lock entries: 14
- Directory hash mismatches: 0
- Missing manifests: 0
- Missing lock entries: 0
- Non-empty publish targets: 0
- Implicit invocation enabled in registry metadata: 0
- Registry-controlled links in active roots: 0
- Publish sandbox entries: 0
- Tool parse errors: 0
- `nature-academic-search` imported into registry: false
- `nature-academic-search` isolation report exists: true

## Managed skills

- chart-visualization
- k-dense-ai-scientific-critical-thinking
- literature-review
- nature-citation
- nature-data
- nature-figure
- nature-paper2ppt
- nature-polishing
- nature-reader
- nature-response
- nature-writing
- rebuttal-writing
- related-work-writing
- yyh211-deep-reading-analyst

## Isolation decisions to preserve

- `nature-academic-search` is not a normal skill package. It contains installer/MCP/server/network/credential-facing components, so it stays outside `registry\skills` and should be treated as a separate external tool candidate.
- `k-dense-ai-scientific-critical-thinking` remains registry-managed but review-required and unpublished.
- Broad Nature skills remain unpublished and explicit-only in registry metadata.

## Reports written in this closeout

- `phase3-final-revalidation-2026-07-07.json`
- `stale-publish-targets-cleanup-2026-07-07.json`
- `registry-status-2026-07-07.md`
- `phase4-simple-publication-plan-2026-07-07.md`
