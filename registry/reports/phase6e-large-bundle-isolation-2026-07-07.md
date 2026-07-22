# Phase 6E Large Bundle Isolation - 2026-07-07

## Conclusion

paper-framework-figure-studio-pro and ppt-master should not be imported as normal registry skills. They are application-scale workflow systems, so Phase 6E records them as external method/workflow sources and leaves their original directories untouched.

## Decisions

- paper-framework-figure-studio-pro: keep external method source; files=4178, scripts=30, risk-hit files=2579.
- ppt-master: keep external workflow system; files=12157, scripts=125, risk-hit files=11942.

## Boundary

- Registry import count: 0
- Active root modified: false
- Publish targets added: 0
- Implicit invocation: disabled by decision

## Rationale

These bundles contain extensive scripts, templates, references, assets, checkpoints, preview/export workflows, and strict execution state machines. Treating them as ordinary skills would make the registry harder to audit and would increase accidental invocation and maintenance risk.

## Future Path

If either workflow becomes important, extract a small explicit wrapper skill or a narrow sub-skill after separate script review. Do not bulk-copy the full project into egistry/skills.
