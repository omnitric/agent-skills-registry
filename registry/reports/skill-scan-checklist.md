# Skill Scan Checklist

Use before importing, updating, or publishing a skill.

Required checks:
- Full directory diff, not only SKILL.md.
- Directory tree SHA256 recorded in skills.lock.json.
- Script files reviewed: ps1, bat, cmd, py, js, ts, mjs, sh, rb, pl.
- Network behavior checked: curl, wget, Invoke-WebRequest, requests, fetch, axios, http clients.
- Destructive behavior checked: Remove-Item, rm, rmdir, del, format, git reset, checkout overwrite.
- Upload/exfiltration checked: POST requests, cloud SDKs, token use, archive upload.
- Shell execution checked: exec, spawn, Start-Process, subprocess, os.system, eval.
- Credential handling checked: env vars, keys, tokens, config files, user home access.
- Unicode/path spoofing checked in filenames and instructions.
- File type spoofing checked: misleading extensions, hidden executables, generated binaries.
- Trigger description checked for over-broad activation.

Disposition:
- accept: safe to stage or publish.
- review_required: copied to registry but not published.
- reject: do not stage or publish.
