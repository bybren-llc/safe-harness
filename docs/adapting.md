# SPDX-License-Identifier: MIT
# SPDX-FileCopyrightText: 2026 ByBren, LLC

# Adapting safe-harness

This guide helps you adapt the safe-harness template for your team.

## Two layers

The harness layer (role cards, skills, in-session build-and-verify loops, evidence schema) ships in this repository. Runtime adapters for Claude Code and Cursor live in `adapters/`. The orchestration layer (always-on managers, briefing, gate routing, merge authority) is a runtime-neutral contract, not part of the core harness. Agent auto-approve and auto-merge stay off; CI checks and independent review are the real gates.

## Fork vs 'Use this template'

Use GitHub's **'Use this template'** button to create a new repository. This gives you a clean history without the template's commit history. If you need to track upstream changes, fork instead, but most teams prefer a clean start.

## Configuration knobs

### 1. Owner identity and CODEOWNERS

Make the template yours with this checklist. Do the steps in order.

1. **Copy the configuration files** to your instance:

   ```bash
   cp templates/harness.yml .github/harness.yml
   cp templates/CODEOWNERS.example .github/CODEOWNERS
   ```

2. **Set your owner identity.** Edit `.github/harness.yml` and set
   `owner_identity` to your GitHub login. This value is used to validate
   `decided_by` fields when dropping requirements sourced from `intent.md`. It
   must match the `decided_by` value when dropping intent-sourced requirements.
   See
   [`constitution/05-evidence-and-traceability.md`](../constitution/05-evidence-and-traceability.md).
3. **Point CODEOWNERS at your owner.** Edit `.github/CODEOWNERS` and replace
   `<your-github-login>` with your actual GitHub login. CODEOWNERS routes
   review requests to your owner (review routing, not ownership; see
   `constitution/05-evidence-and-traceability.md`). It does not enforce
   reviews on its own.
4. **Record your own delegation, if you delegate.** If you delegate Low-tier
   HITL merges, record your own `hitl_delegate` under your own owner concur, as
   [D1 in
   `constitution/05-evidence-and-traceability.md`](../constitution/05-evidence-and-traceability.md#d1-delegated-hitl-low-tier-only)
   describes. Never inherit this template's delegation records; they do not
   apply to your repository.
5. **Set review rules.** Configure branch protection or rulesets in your GitHub
   repository as [`docs/branch-protection.md`](branch-protection.md) describes.
   Keep its settings as written there, including required approvals. Change them
   only after your owner records that decision.
6. **Verify.** Run the trace checks after editing:

   ```bash
   bash trace/test-fixtures.sh
   bash trace/check.sh
   ```

   The fixtures use the placeholder `example-owner` and need no change.

### 2. Roles roster

Edit the seat assignments table in `README.md` (the "This repo's seat assignments" section). Replace the placeholder assignments with your team's actual seat holders. Keep the role names on the left; update only the assignments on the right.

See `constitution/01-round-table.md` for seat definitions and `roles/` for detailed role cards.

### 3. Issue tracker

The template uses GitHub Issues by default. Issue templates live in `.github/ISSUE_TEMPLATE/`:
- `bolt.yml` — Delivery work (spine A)
- `decision.yml` — Decision concurrence requests
- `requirement.yml` — REQ state changes

Labels are defined in `.github/labels.yml`. Customize work types, risk tiers, and O2 items to fit your process.

If you keep Linear or another tracker, see `constitution/05-evidence-and-traceability.md`. Map tracker IDs to GitHub Issues using the format in `trace/schema.md` (example: `examples/round-table/linear-saf-map.csv`).

### 4. Agent runtimes

The template supports Cursor, Claude Code, Codex, and other runtimes. Adapter entry points:
- `adapters/cursor/AGENTS.md` — Cursor agent entry point
- `adapters/claude-code/AGENTS.md` — Claude Code agent entry point
- `adapters/codex/AGENTS.md` — Codex agent entry point

Root agent entry point: `AGENTS.md`. Codex reads that file natively. How to launch each runtime from this repo: `docs/runtimes.md`.

Skills live in `skills/` as `skills/<slug>/SKILL.md`. Each runtime's adapter maps the canonical skill tree. See `skills/README.md`.

Other runtimes: add an adapter following this pattern. A runtime that does not auto-load `skills/` requires a manual skill import. Do not add adapter stubs here before they exist.

### 5. Branch protection

See `docs/branch-protection.md` for the complete branch protection policy and intended GitHub settings.

**Merge authority:** See `constitution/03-cd-and-hitl.md`. The template default: Delivery and cloud agents never merge. Nobody merges their own authored change. Merge execution follows risk-tier and environment rules.

## Running checks locally

Before opening or updating a PR, run these checks from the repo root:

```bash
# Trace validation
bash trace/check.sh

# Skills frontmatter
python3 skills/check-frontmatter.py

# Denylist
python3 scripts/check-denylist.py
python3 scripts/test_check_denylist.py

# Trace fixtures
bash trace/test-fixtures.sh
bash trace/fixtures/run.sh

# Template-ready (for template maintainers)
bash trace/check-template-ready.sh .        # CI scope
bash trace/check-template-ready.sh . --full # full repo
```

**Template-ready denylist:** The `check-template-ready.sh` script reads denied terms from `.template-ready-denylist.local` (untracked and gitignored). In CI, the `wave0-checks.yml` workflow generates this file on the fly from `owner_identity` in `.github/harness.yml`, plus the optional repo secret `TEMPLATE_READY_DENYLIST_EXTRA` (which is unset by default). If the generated denylist is empty or missing, the check fails. For local development, copy `.template-ready-denylist.example` (which contains placeholders) to `.template-ready-denylist.local` and replace the placeholders with your actual denied terms.

CI workflows live in `.github/workflows/`:
- `wave0-checks.yml` — Structure, links, markdown syntax (blocking)
- `trace-check.yml` — Requirements trace validation (blocking when `spec.md` has REQ IDs and `trace/.blocking` exists; see `docs/ci/trace-check.md`)
- `api-contract.yml` — OpenAPI contract checks (warn-only)
- `doc-drift.yml` — Documentation drift detection (warn-only)

See `AGENTS.md` for the required local checks before opening a PR.

## What not to change

Do not modify these governance invariants:

- Constitution files (`constitution/`) define the binding rules. Propose changes via PR with human review.
- Evidence fields in `constitution/05-evidence-and-traceability.md` (evidence_id, exact_head, actor, gate, req_ids, issue) are canonical. Do not rename or remove these fields.
- Trace map schema (`trace/schema.md`) and validation logic (`trace/check.sh`, `trace/validate-trace.sh`) enforce traceability. Changes require human review.
- Gate types and merge authority (`constitution/03-cd-and-hitl.md`) ensure safety. Downgrades require written rationale at QAS.
- CODEOWNERS routes review requests for governance files. Required reviews and checks come from branch protection or rulesets.

You may adapt risk tiers, O2 items, and seat assignments to fit your team. The constitution documents the **what** and **why**; your instance configures the **who** and **when**.

## Worked example

See `examples/round-table/` for operating notes and config for one instance.
