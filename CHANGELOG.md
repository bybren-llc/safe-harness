# Changelog

All notable changes to this project are documented in this file.

Format follows Keep a Changelog conventions. Product versions use SemVer (`MAJOR.MINOR.PATCH`). Semver repos (this repo, safe-harness) are exempt from the per-merge calver tag (`vYYYY.MM.DD-<shortsha>`). Their merges ride into the next semver release, and a semver bump needs the HITL's (owner's) concur. GM ruling of 2026-11-03. See [`roles/release-rte.md`](roles/release-rte.md).

Release · RTE tags product SemVer at the main merge SHA, and re-PASSes that SHA first if it differs from the PASSed PR head, per [`roles/release-rte.md`](roles/release-rte.md).

Each merged row is `PR number — one-line summary (7-char merge SHA)`, taken from `git log --first-parent main` from the first Wave 0 commit through HEAD.

## [Unreleased]

### Changed

- v1.0 cleanup: Low-path wording matches #95 (RTE executes Low after RTE PASS, GM as backup); nobody merges their own authored change, owner included; D1 example points at the decisions-log record; exit-state name `MERGED (delegated to the GM or Release · RTE)` in labels, constitution/01, constitution/05, and the delivery bolt brief.

## [1.0.3]

Everything merged after the v1.0.2 tag (`fb40864`) through main `a4367bb`. One PATCH bump. Rows from `git log --first-parent --reverse v1.0.2..a4367bbe6ec57559ae68cde04a83a2139a169e0c`.

### Added

- #97 — docs: add contributor-team onboarding guide (`998c24f`)
- #101 — Adopter owner-setup checklist in adapting.md; link from README (`143c425`)

### Changed

- #94 — docs: fix four moved outside doc links (`625fb33`)
- #98 — docs: align onboarding guide with AGENTS.md and README map (`776dae7`)
- #99 — docs: refresh onboarding issue map for ready briefs (`41db8b5`)
- #102 — #83 Batch A: G1 COMMENT-review reason, librarian duty, README label, labels.yml text (`5ce675c`)
- #103 — #83 Batch B: retro skill north-star bullet and retro source row (`8a7f80d`)
- #104 — #83 Batch C: README CI roots, doc map, examples nits, annotate prove/ records (`e17e961`)
- #105 — #49 docs follow-ups: Issues as work tracking, ADR 0015 commit, ADR quote blocks (`4b4407a`)
- #106 — PR template: replace prefilled Requirements: N/A with a placeholder; one rule in the docs (`e8fa87f`)
- #100 — Scan CLAUDE.md in the template-ready check; mark AGENTS.md as single source (`b4baadc`)
- #95 — constitution: RTE executes Low merges after RTE PASS, GM as backup (`72a6b64`)
- #113 — docs: v1.0 cleanup, onboarding issue map and Req trailer bootstrap (`a4367bb`)

## [1.0.2]

v1.1 W0/W0.5 groundwork. Tagged at `fb40864`.

### Added

- #86 — v1.1 W0: runtime loader pointer files (`8cab323`)
- #88 — docs: v1.1 W0.5 design surface and runtime launch runbook (`fb40864`)

### Changed

- #87 — v1.1 W0.5: link scan covers docs/ and examples/; warn-only prove/ history allowlist (`a73df9b`)

## [1.0.1]

### Docs

- #84 — README generalized to show dual-spine use (code + stories/research); branch-protection and release-flow wording updated to reflect configured ruleset

## [1.0.0]

First product release of safe-harness. Release · RTE tags `v1.0.0` at the main merge SHA, and re-PASSes that SHA first if it differs from the PASSed PR head, per [`roles/release-rte.md`](roles/release-rte.md).

### Added

#### Constitution and governance

- #2 — Land Wave 0 constitution pack and thin CI (`740eb2a`)
- #4 — D-P1 steps 6–8 evidence and measure (`333edff`)
- #5 — Wave 0 meta-cycle retro and D1 decision pack (`8cbf842`)
- #6 — Wave 1 repo-only source of truth: constitution/05+03 amendments, trace registry, D1 (`6a06388`)
- #22 — Release · RTE merge-rights amendment (`d88c884`)
- #23 — Link-health and rot-detection spec (`8a9ab71`)
- #27 — Delegation map and #22 follow-ups (`132f890`)
- #41 — Branch-protection policy and apply/verify checklist (`afbaf4f`)
- #47 — AGENTS.md entry points + CODEOWNERS coverage (`202d29c`)
- #63 — L1: MIT license, NOTICE, SPDX headers and CITATION (`91c24b7`)
- #61 — Genericize template surfaces to role terms and owner placeholders (`f0ef5d7`)

#### Templates

- #3 — D-P1 delivery bolt brief and checklist (`acd9f38`)
- #44 — Pull-request template and decision-log standing-concur row (`f90ec1f`)

#### Skills

- #32 — v1.0 skills library (`e52ca70`)

#### CI checks

Warn-only jobs do not block merge.

- #31 — API contract workflow (warn-only oasdiff + Schemathesis) (`79c92ed`)
- #43 — Skills frontmatter and skills/ link scan in CI (warn-only) (`c4a59c4`)
- #48 — doc-drift + trace/ link coverage checks, warn-only (`606d4b6`)
- #51 — trace-check validations, warn-only (`27fbc68`)
- #62 — trace: read decided_by owner from `.github/harness.yml`, fail closed (`91a7609`)

#### Docs

- #59 — Rewrite README for v1.0 (generic, template-ready) (`7fc391d`)
- #65 — Add adaptation guide, owner placeholders and template-ready check (`ffbaf06`)

#### ADRs and decision log

- #34 — 17 MADR ADRs and decision log (`2d45cf8`)

### Changed

#### Release flow

- #29 — Reconcile `release/flow.md` with constitution/03, constitution/05, and the Release · RTE card (`42dfe93`)

#### Renames

- #45 — Rename constitution/05 and role cards (`bfb7cef`)

### Fixed

- #42 — CodeRabbit follow-ups on v1.0 skills (`5afd7d5`)

### Security

- #38 — Privacy scrub and fail-closed local denylist check (`0abdbca`)
- #79 — G-hardening: SecEng PASS at exact head as a merge condition; fail-closed conflict-marker check (`1c0f94d`)

## Known follow-ups (v1.0.1 / v1.1)

Open issues. Titles are the issue titles as filed. Not part of 1.0.0.

- #52 — [v1.0.1 must-fix] Denylist: reject U+FEFF/NUL in decoded text; scan file and folder names, alongside the CI-secret denylist (v1.1)
- #55 — skills: follow-ups from #42 CodeRabbit review (duplicate frontmatter keys, skills/ link coverage, registry-PR wording)
- #56 — PR template: add a decision-pack link field (v1.1)
- #57 — PR template: don't prefill 'Requirements: N/A' once spec.md has REQ IDs
- #35 — v1.1: harden API contract workflow (SHA pin, oasdiff checksum, warn-only installs)
- #7 — Trace-check blocking validations
