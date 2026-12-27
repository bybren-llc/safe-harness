# Specification

**Ownership:** HUMAN-OWNED (the owner only)  
**Kind:** Adopter template

---

## Personal boundary rule

**NEVER include personal-vault content, story IP, or private-storage facts in this file or the repository.**

Prohibited: personal vault paths/excerpts, story IP (character names, plot details), private-storage facts (LAN IPs, tokens, `/home` paths).

**How to reference:** Cite by concept name only. Never paste actual IPs, tokens, paths, or personal details.

---

## Overview

safe-harness is a multi-runtime template for everyday, safe AI-assisted development. Humans set direction and keep the safety gates. Agents execute. Governance lives in `constitution/`. Seat cards live in `roles/`.

## Requirements

Requirements are derived from this spec and tracked as REQ-<CMP>-NNN IDs in `requirements/` and `trace/trace-map.yaml`. Each requirement references a spec anchor as its `source`.

### Repository as sole source of truth {#source-of-truth}

**REQ-CON-001** The GitHub repository is the sole source of truth for intent, spec, plan, requirements, trace map, review findings, and evidence. Work items are tracked in GitHub Issues.

### Human and agent ownership split {#human-agent-ownership}

**REQ-CON-002** Humans own and accept only design (`intent.md` + `spec.md`). Agents own plan, issues, code, tests, PRs, evidence, the requirements registry, and the trace map, subject to human review gates in CODEOWNERS and `constitution/03`.

### Requirements tracing framework {#requirements-tracing}

**REQ-TRC-001** Requirements use `REQ-<CMP>-NNN` IDs tied to `arch/components.yaml`, with Placed / Deferred / Dropped / Missing states, exit criteria, metrics, and evidence linkage per `trace/schema.md` and `constitution/05`.

### Trace-check CI enforcement {#trace-check-enforcement}

**REQ-TRC-002** `.github/workflows/trace-check.yml` validates the trace map. After this spec has REQ IDs and `trace/.blocking` exists, trace-check is blocking. Commit trailers (`Req:`) and the PR `Requirements:` line must reference real REQ IDs once any REQ ID exists in this file.

### Trace-check workflow {#trace-check-workflow}

**REQ-WFL-001** The read-only `trace-check` workflow runs on `pull_request` and on `push` to `main`, with `permissions: contents: read`, and passes event context only via `env:` (never interpolating `github.event.*` into `run:`).

## Architecture

Component registry: `arch/components.yaml`. Trace and requirements: `trace/`, `requirements/`.

## Interfaces

CI workflows under `.github/workflows/` (including `trace-check.yml`). Agent entry: `AGENTS.md`.

## Metrics

Success metrics M1–M6 are locked for this template (see `examples/round-table/metrics.md` and decision log). Each requirement ties to a metric in the trace map.

---

**Note:** This file is human-owned under constitution/05. Agents own plan, issues, code, tests, PRs, and evidence. Design (intent.md + spec.md) remains human responsibility. See CODEOWNERS for review requirements.
