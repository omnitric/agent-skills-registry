# Publish Policy

Publish is per skill, not whole-root.

Default state:
- registry/skills is the trusted source.
- publish/* contains only links or controlled copies for specific agents.
- staging, archive, backups, reports are never agent skill roots.

Allowed targets:
- publish/codex
- publish/gemini
- publish/antigravity
- publish/cc-switch

Publish gates:
1. manifest exists.
2. lock entry exists.
3. directory hash matches lock.
4. latest scan disposition is accept.
5. target agent is listed in manifest.publish_targets.
6. rollback path is recorded.

Never publish:
- backup folders.
- vendor/cache/scratch folders.
- same-name variants without canonical decision.
- high-risk scripts without explicit manual approval.
