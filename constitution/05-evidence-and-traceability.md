# 05 — Evidence & Source of Truth

---

## Repository as sole source of truth

**System of record:** Name your system of record (SoR) here — GitHub, Linear, or your chosen issue tracker.

The repository is the **sole source of truth** for intent, spec, plan, requirements, trace map, review findings, and evidence. Work items are tracked in your chosen issue tracker (GitHub Issues recommended).

**Evidence canonical in repo:** Evidence is canonical in this repository. Vaults (personal, private storage) and knowledge base cite evidence by link without duplicating it. Never copy repo evidence into private vaults.

### Human vs. agent ownership split

**Humans own and accept only design (intent + spec):**
- `intent.md` — the owner owns and accepts; agents may propose edits but **never merge**
- `spec.md` — the owner owns and accepts; agents may propose edits but **never merge**

**Agents own everything else end-to-end:**
- Plan, GitHub Issues, code, tests, PRs, evidence
- **Requirements registry** (`requirements/`) — agents author; human-reviewed PR required
- **Trace map** (`trace/`) — agents author; human-reviewed PR required
- **Constitution changes** — agents author; human-reviewed PR required

**CODEOWNERS review routing** (not ownership):

`.github/CODEOWNERS` requests <owner_identity> review for:
- `intent.md`, `intent/`, `spec.md` (human-owned design)
- `requirements/` (agent-authored, any REQ-ID add/change/removal needs human review)
- `constitution/` (agent-authored constitution changes need human review)
- `trace/` (agent-authored trace map needs human review)

Agents may open PRs touching these files but must not merge them, except the GM or Release · RTE may merge `constitution/` changes only under the conditions in `constitution/03-cd-and-hitl.md`, including the owner's recorded own-words concurrence at exact head. Use the `needs-owner-concur` label on PRs awaiting the owner's review.

**Distinction:** Humans own design (accept/reject intent and spec content). Agents own execution (author requirements, trace, constitution changes, code, tests), but human review is required before merge. CODEOWNERS routes the review request. The merge-seat policy (`constitution/03-cd-and-hitl.md`) enforces the review; branch protection only requires a pull request and the named status checks, with 0 approvals (see `docs/branch-protection.md`).

### Studio's write path

Studio drafts `intent.md` and `spec.md` and hands them to Delivery. Delivery commits them in a PR. The owner reviews (requested via CODEOWNERS) before merge.

### GitHub Issues for work tracking

Work items use GitHub Issues with structured templates:
- **Bolt / Unit of Work** (spine A: Delivery)
- **Requirement** (REQ-<CMP>-NNN state changes)
- **Decision** (decision concurrence requests; not design ownership)

Branch naming: `<issue#>-slug` (e.g., `42-add-trace-check`)  
Commit trailers: `Refs #N` (references issue) + `Req: REQ-<CMP>-NNN` (satisfies requirement). While `spec.md` has no REQ IDs, use `Req: N/A (bootstrap)` (accepted and flagged). Once any REQ ID exists in `spec.md`, `N/A` and `N/A (bootstrap)` are rejected.  
PR body: `Requirements: REQ-<CMP>-NNN, REQ-<CMP>-MMM` line. Bare `Requirements: N/A` is allowed only while `spec.md` has no REQ IDs (flagged); once REQ IDs exist, `N/A` is rejected.

Labels (documented in `.github/labels.yml`):
- Work types: `bolt`, `requirement`, `decision`, `needs-concur`, `needs-owner-concur`
- Risk tiers: `tier:low`, `tier:medium`, `tier:high`
- O2 items: `o2:pricing`, `o2:refunds`, `o2:auth`, `o2:deploy-ci`, `o2:secrets`, `o2:privacy`
- Exit states: `exit:qas`, `exit:rte`, `exit:hitl`, `exit:merged`, `exit:merged-delegated`, `exit:merged-rte`
- Gates: `gate:rnd`, `gate:plan`, `gate:concur`, `gate:execute`, `gate:measure`

**GitHub milestones:** One milestone per increment. Document milestones; create them manually or via approved automation.

---

## Requirements = definition of success

**Requirements** are REQ-<CMP>-NNN IDs derived from `spec.md`. Each requirement has:
- `source`: spec.md#anchor (or intent.md#anchor)
- `exit_criterion`: Concrete pass/fail condition
- `metric`: a success metric defined in constitution/00

See `requirements/README.md` for trace states (Placed / Deferred / Dropped / Missing) and format.

**Trace map path:** `trace/trace-map.yaml` (fixed). Schema: `trace/schema.md`.

### Deferred and Dropped requirements

**Deferred** requirements must include:
- `rationale`: Why deferred and conditions for revisiting
- `decided_by`: Decision owner (the GM, owner_identity from .github/harness.yml, or "owner_identity + the GM")
- `decided_at`: ISO 8601 date (YYYY-MM-DD)
- `defer_to`: Target date or milestone reference (e.g., "YYYY-MM-DD" or a named milestone)

**Dropped** requirements must include:
- `rationale`: Why permanently removed
- `decided_by`: Decision owner
- `decided_at`: ISO 8601 date

**Special rule:** Dropping a REQ whose `source` is `intent.md#*` requires owner sign-off. Record as `decided_by: <owner_identity>` (exactly matching `.github/harness.yml`) plus a link in `rationale`.

**Deferred dates:** `defer_to` and `decided_at` live in the trace map entry only, never in GitHub Issue fields.

---

## Evidence before HITL

Evidence lands before Ready for Review / HITL decision pack. Principles:
- Evidence over assertion
- Bolt exits on evidence, not a date
- Four always-on evidence types + conditional (UI / RLS / perf / `#EXPORT_CRITICAL`) — map per Bolt

## Portable evidence IDs (updated schema)

Do not rely on Claude-only session IDs. Each runtime posts a portable ID:

| Field | Rule |
| --- | --- |
| `evidence_id` | Runtime-native unique ID (session, run, cloud agent id, local run uuid) |
| `runtime` | `claude-code` \| `cursor` \| `codex` \| `local` \| … |
| `exact_head` | Commit SHA or PR head |
| `issue` | GitHub Issue reference `#N` |
| `actor` | Agent id or human handle |
| `gate` | Which gate this evidence satisfies |
| `req_ids` | List of REQ-<CMP>-NNN IDs this evidence addresses |

**Issue field:** use `issue` (GitHub Issue reference), not a tracker-specific key. Evidence rows must include `req_ids` list.

---

## Trace enforcement

The `.github/workflows/trace-check.yml` CI workflow validates:
1. Every **Placed** requirement has at least one evidence row with its ID in `req_ids`
2. No requirements in state **Missing** (CI fails)
3. **Deferred** and **Dropped** requirements have: `rationale`, `decided_by`, `decided_at`
4. **Deferred** requirements have: `defer_to`
5. Requirements with `source: intent.md#*` that are Dropped must have `decided_by` matching `.github/harness.yml` `owner_identity` (exactly)
6. Evidence rows must have required fields: `evidence_id`, `exact_head`, `actor`, `gate`

**Blocking activation gate:** Trace-check is blocking when `spec.md` has REQ IDs **and** the CODEOWNED marker file `trace/.blocking` exists. Until both conditions are met, validation findings remain warn-only. Structural failures (invalid YAML, owner-identity, fixture suites) still fail the job in any mode.

**Validations enforced by `trace/check.sh`:**
- Spec REQ ↔ trace-map reconciliation
- Empty trace map in blocking mode enforcement
- `requirements/*.yaml` registry validation
- Issue + PR `Requirements:` linkage enforcement
- Commit trailer (`Req:`) scanning over the PR or push range
- Evidence rows from bolt briefs/decision packs
- Source-anchor validation (intent.md or spec.md anchors exist)

CI workflow notes: [`docs/ci/trace-check.md`](../docs/ci/trace-check.md).

### CI scope

**Blocking trace-check** (`.github/workflows/trace-check.yml`) covers repo-internal gaps only:
- REQ with no ARC component (from `arch/components.yaml`)
- REQ with no GitHub Issue reference
- PR with no REQ linkage (when required)
- Missing or unevidenced REQs
- Deferred/Dropped missing required fields

**Non-blocking scheduled check** (separate workflow, read-only):
- Cross-system link validation (issue tracker archive, external URLs)
- spec.md anchor existence validation
- Evidence URL reachability

External link checks remain non-blocking to avoid failing builds on transient network issues.

---

## Independence detectable

QAS and SecEng actors must be distinguishable from implementer in GitHub (assignee/reviewer labels or explicit fields). Prose-only "we were careful" is insufficient for High tier.

---

## Exit states (canonical names)

Use consistent labels across runtimes. Human approval is distinct from merge execution; record who executed the merge.

1. Ready for QAS  
2. Approved for RTE  
3. Ready for HITL  
4. **MERGED (HITL only)** — the owner executed the merge (human approval + execution). When the owner executes the merge, it is **MERGED (HITL only)**, D1 or not.
5. **MERGED (HITL-delegated)** — Low tier only; delegated HITL (D1). When the GM or Release · RTE executes a Low merge that has a D1 `hitl_delegate` record that names or covers the actual merge executor, the exit state is **MERGED (HITL-delegated)**. A GM delegation does not cover Release · RTE unless the record says so.
6. **MERGED (delegated to the GM or Release · RTE)** — the GM or Release · RTE executed a trunk merge under `constitution/03`. Record `merged_by` (the GM | Release · RTE), exact-head SHA, independent QAS APPROVE (the GM's independent QAS APPROVE when RTE executed), `SecEng: <review-id> PASS or PASS-with-notes at <exact head sha>` when SecEng issues that status (Low may record N/A with rationale), RTE PASS on the exact head when RTE executed and when the GM merges Low as RTE's backup, and the owner's recorded concur on constitution/, High, and O2 where required. This is not a HITL merge. When the GM or Release · RTE executes a Low merge that has a D1 `hitl_delegate` record that names or covers the actual merge executor, the exit state is **MERGED (HITL-delegated)**. A GM delegation does not cover Release · RTE unless the record says so. When the owner executes the merge, it is **MERGED (HITL only)**, D1 or not. Without a D1 record that names or covers the executor, a GM or Release · RTE merge uses **MERGED (delegated to the GM or Release · RTE)**.

### D1: Delegated HITL (Low tier only)

At **Low tier** only, HITL may be delegated with a structured `hitl_delegate` record. ADR-style accountability is required: who delegated, what was delegated, when, and a link to the record. Adopters record their own `hitl_delegate` under their own owner concur.

This repo's standing record is the decisions-log entry [Relayed Wave 0 delegated-HITL merge authorization](../docs/decisions/log.md#relayed-wave-0-delegated-hitl-merge-authorization). Provenance: SAF-1 comment `54d37e98`.

```yaml
hitl_delegate:
  delegating_actor: the owner
  delegate_actor: the GM
  authorization_url: ../docs/decisions/log.md#relayed-wave-0-delegated-hitl-merge-authorization
  scope: low  # Must be "low" only
  delegated_what: Low-tier HITL merge execution (standing Wave 0 authorization)
  delegated_at: 2026-10-28
```

Accountability fields (required on every `hitl_delegate` record):

| Field | ADR question |
| --- | --- |
| `delegating_actor` | Who delegated |
| `delegated_what` | What was delegated |
| `delegated_at` | When |
| `authorization_url` | Link to the record |

Exit label: `MERGED (HITL-delegated)` (distinct from `MERGED (HITL only)`).

**Restrictions:**
- **Low tier only** — delegated HITL not allowed at Med/High
- Delegation must be explicit, recorded, and scoped
- Delegate may not further delegate

---

## Cycle time (metrics)

**Primary measure:** First PR opened to merge (PR lifecycle)  
**Secondary measure:** Issue opened to closed (issue lifecycle)

Report cycle time per Bolt in prove/ records. Track blocking gates separately (QAS turnaround, HITL turnaround).

---

---

## GitHub writes

Agents may create work items in your chosen issue tracker using the structured templates. Constitution changes require explicit owner concurrence before merge.
