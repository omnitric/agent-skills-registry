# Phase 3 nature-* Version Split Report

Generated: 2026-07-07

Scope: read-only fingerprinting across active skill roots. No migration, rename, publish, or deletion was performed.

| Skill | Copies | Active | Backups | SKILL.md variants active/all | Dir variants active/all | Scripts | Recommendation |
|---|---:|---:|---:|---:|---:|---:|---|
| nature-academic-search | 8 | 6 | 2 | 2/3 | 2/3 | 8 | diff_before_canonicalize |
| nature-citation | 8 | 6 | 2 | 2/3 | 2/3 | 8 | diff_before_canonicalize |
| nature-data | 8 | 6 | 2 | 2/3 | 2/3 | 0 | diff_before_canonicalize |
| nature-figure | 8 | 6 | 2 | 2/3 | 2/3 | 8 | diff_before_canonicalize |
| nature-paper2ppt | 8 | 6 | 2 | 2/3 | 2/3 | 0 | diff_before_canonicalize |
| nature-polishing | 8 | 6 | 2 | 2/3 | 2/3 | 0 | diff_before_canonicalize |
| nature-reader | 8 | 6 | 2 | 2/3 | 2/3 | 0 | diff_before_canonicalize |
| nature-response | 8 | 6 | 2 | 2/3 | 2/3 | 0 | diff_before_canonicalize |
| nature-writing | 8 | 6 | 2 | 2/3 | 2/3 | 0 | diff_before_canonicalize |

Recommendations:
- `candidate_identical_active_copies`: active copies have one directory hash; choose canonical source later, then stage non-destructively.
- `diff_before_canonicalize`: active copies differ; compare SKILL.md plus scripts/references/assets before choosing canonical.
- `only_backup_like_seen`: do not stage until an active source is selected explicitly.
