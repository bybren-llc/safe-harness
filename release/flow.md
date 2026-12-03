# Release flow (continuous deployment)

**Path:** `release/flow.md`
**Scope:** Spine (A) delivery
**Owner:** Release · RTE · **Reader of record:** Ops · CoS (morning roll = read of the live queue)
**Time zone:** America/New_York (all times ET)
**Grounded in:** `constitution/01-round-table.md`, `constitution/02-safe-ai-dlc.md`, `constitution/03-cd-and-hitl.md`, `constitution/05-evidence-and-traceability.md`, `roles/release-rte.md`, `roles/qas.md`, `roles/seceng.md`, `roles/gm-architect.md`, `roles/delivery-lead.md`, `templates/delivery-bolt-brief.md`, `.github/workflows/wave0-checks.yml`

> Precedence: if anything here conflicts with `constitution/`, the constitution wins. `constitution/03` always governs merge authority. This file operationalizes policy.

---

## 1. Purpose

Each PR **ships as soon as its gates pass**. There is no release window, no batching, and no scheduled release day: one approved PR = one merge. Tag and GitHub Release publication is owned by Release · RTE after merge, per `roles/release-rte.md`.

The constitution requires this:
- "SDLC target = **continuous deployment**. Mainline stays releasable. Gates prove safety without long freeze windows." (`constitution/03-cd-and-hitl.md`)
- "**Default branch** — `main` is trunk; always releasable" and "**Releases** — Tag from `main` when ready; no separate release branches" (`constitution/03-cd-and-hitl.md`)
- "**Merge queue** — Prefer queue over freeze" (`constitution/03-cd-and-hitl.md`) — the queue orders PRs one at a time; it never holds approved PRs to release together.
- Bolts exit on **evidence, not a date** (`constitution/02-safe-ai-dlc.md`).
- The constitution's freeze gate (`Freeze-the-train`, quoted verbatim from `constitution/03-cd-and-hitl.md`) is "**Exception only** (critical SecEng / prod incident)" (`constitution/03-cd-and-hitl.md`; `constitution/00-north-star.md` non-goals).

**What "deploy" means in a repo with no runtime target:** the release is the merge to `main` plus tag and GitHub Release publication. Tag and GitHub Release publication is owned by Release · RTE after merge, per `roles/release-rte.md`. A release that contains prod-risk tier changes (migrations, money/pricing/refunds, auth/permissions, deploy CI/workflows, prod secrets, privacy-boundary (O2)) is tagged only after the HITL's concur on that release; all other releases are tagged once RTE PASS is recorded. A merge does not publish the tag or GitHub Release.

Ops · CoS reads this file plus the live queue for the morning roll (§8). `constitution/03` is the policy; this file is the operating procedure; the queue is the state.

## 2. Who owns what

| Seat | Owns (for this file's purposes) | Source |
| --- | --- | --- |
| **Release · RTE** | **Release flow** (the per-PR release check, RTE PASS/HOLD) and **release notes** (one per merge). Tag and GitHub Release publication is owned by Release · RTE after merge, per `roles/release-rte.md`. **May merge** once the GM's QAS APPROVE + SecEng PASS (or PASS-with-notes) + its own RTE PASS are on the exact head (Med, High, O2; Low may mark N/A with rationale) and the owner's concur is recorded wherever the constitution requires it; never its own change; never High/O2 or `constitution/` changes without the owner's recorded concur | `roles/release-rte.md` |
| **Ops · CoS** | Digests and rolls of the live queue; the Monday weekly trace/flow aggregate (Ops-owned; not defined here); the owner concurrence queue; org chart; escalations |  `constitution/07-roles-and-lanes.md`; `roles/ops-cos.md` |
| **Dispatcher · Board** | Tracking board; scheduled read-only sweep (time set by the adopter). Surfaces only: never decides, posts, or merges |  `constitution/07-roles-and-lanes.md`; `roles/dispatcher-board.md` |
| **Delivery · Lead** | Bolt execution; fix routing; CodeRabbit triage; evidence and decision-pack authoring; sends RTE the **ready for release check** packet | owns spine (A) delivery: Bolts, CD health, adapters, prove (paraphrase of `roles/delivery-lead.md` mission); packet handoff |
| **QAS** | Independence gate; "evidence sufficiency before RTE/HITL"; **never collapse** |  `roles/qas.md`, `constitution/02-safe-ai-dlc.md` |
| **SecEng** | Security / privacy-boundary / secrets; negative authority; **never collapse** |  `roles/seceng.md` |
| **the GM** | GM / lead ARCHitect; org locks; merges under the owner's HITL record (one of the three permitted mergers) | `roles/gm-architect.md` |
| **the owner** | HITL / POPM; "Final merge authority; decision packs; business-context gate"; may merge a change they did not author | `constitution/01-round-table.md` |

**Who may merge**: only **the owner**, **the GM**, and **Release · RTE**. **Release · RTE** executes Low-tier merges after RTE PASS, with **the GM** / lead ARCHitect as backup. Med: the GM, Release · RTE, or the owner. **the owner** (HITL) may merge any change they did not author. Nobody merges their own authored change, including the owner. Every merge is a squash with the head SHA pinned and no Co-authored-by trailers. Every other agent — Delivery · Lead, implementers, cloud agents, specialists (QAS, SecEng, BSA-like, etc.) — **never merges**.

Escalation path : Delivery · Lead escalates "via Ops · CoS or the GM — not the owner-direct unless the owner in-thread" (`roles/delivery-lead.md`).

### 2.1 "Ready for release check" packet (Delivery · Lead → RTE)

Posted on the PR (or linked GitHub Issue) only once QAS APPROVE and SecEng clearance (or a Low-tier N/A with rationale) are both on the exact head. **The RTE check fires immediately on packet arrival.**

- PR link + **head SHA** (exact-head — "Evidence and CI must refer to the exact commit/PR head under review", `constitution/03-cd-and-hitl.md`)
- GitHub Issue `#N` (work tracking for the item; not approval or concur
  evidence; `constitution/05-evidence-and-traceability.md`)
- Risk tier (Low / Med / High) + O2 checklist
- Gate checklist (§4) with a link per row
- Decision pack link (`templates/delivery-bolt-brief.md` → "Decision pack (constitution/03 minimum)")
- Portable evidence rows (`evidence_id`, `runtime`, `exact_head`, `issue`, `actor`, `gate`, `req_ids`)
- `Requirements:` line / REQ IDs (see G6)

If the head SHA moves after the packet is sent, the packet and any RTE PASS are void; Delivery re-sends against the new head (exact-head rule).

## 3. Per-PR release flow

```
Implement → Ready for QAS
          → QAS APPROVE (QAS independent COMMENT review, on exact head)
          → SecEng PASS (or PASS-with-notes, on exact head; Med, High, O2; Low may mark N/A with rationale)
          → Approved for RTE ── Delivery sends ready packet ── RTE check fires immediately
          → ┌ RTE PASS (release check)                 ┐  in parallel
            └ the owner concur (HITL decision pack), where required ┘
          → Ready for HITL (gates present)
          → Merger = the GM, or Release · RTE, or the owner
            → MERGED (HITL only)           if the owner executed (D1 or not)
            → MERGED (HITL-delegated)      if the GM or Release · RTE executed a Low merge that has a D1 hitl_delegate record that names or covers the actual merge executor
            → MERGED (delegated to the GM or Release · RTE)   if the GM or Release · RTE executed without a D1 record that names or covers the executor
          → Tag and GitHub Release publication is owned by Release · RTE after merge, per roles/release-rte.md
            (not part of this merge; deploy CI / workflows remain O2 — see constitution/03 O2 list)
```

- Canonical exit-state labels are verbatim from `constitution/05-evidence-and-traceability.md`: "Ready for QAS", "Approved for RTE", "Ready for HITL", "MERGED (HITL only)", "MERGED (HITL-delegated)", "MERGED (delegated to the GM or Release · RTE)". Do not rename them. Record who executed the merge. When the GM or Release · RTE executes a Low merge that has a D1 `hitl_delegate` record that names or covers the actual merge executor, the exit state is **MERGED (HITL-delegated)**. A GM delegation does not cover Release · RTE unless the record says so. When the owner executes the merge, it is **MERGED (HITL only)**, D1 or not. Without a D1 record that names or covers the executor, a GM or Release · RTE merge uses **MERGED (delegated to the GM or Release · RTE)**, not **MERGED (HITL only)** (`constitution/01-round-table.md`, `constitution/05-evidence-and-traceability.md`).
- "Where required" for the owner's concur matches `constitution/03-cd-and-hitl.md`: `constitution/`, High, and O2 need the owner's recorded own-words concur. Med = one human decision pack. Low = Release · RTE merges after RTE PASS, with the GM as backup; no auto-merge (tests + evidence types met); human assignee still named. Low-tier delegated HITL uses the `constitution/05-evidence-and-traceability.md` D1 `hitl_delegate` record. Two distinct humans at High is recommended guidance, not a gate.
- **Merger**  `constitution/03-cd-and-hitl.md` "Who may execute a trunk merge": only **the owner**, **the GM**, and **Release · RTE**. **Release · RTE** executes Low-tier merges after RTE PASS, with **the GM** / lead ARCHitect as backup. Med: the GM, Release · RTE, or the owner. **the owner** (HITL) may merge any change they did not author. Nobody merges their own authored change, including the owner. Every merge is a squash with the head SHA pinned and no Co-authored-by trailers. RTE merge conditions: (a) required checks green on the exact head, (b) the GM's independent QAS APPROVE on the exact head, (c) SecEng PASS (or PASS-with-notes) on the exact head (Med, High, O2; Low may mark N/A with rationale), (d) RTE's own PASS on that same head (any tier — an RTE-executed merge always needs RTE PASS on the exact head), (e) the owner's recorded own-words concur on `constitution/`, High, and O2, (f) RTE did not author the change, (g) never over a standing HOLD. QAS APPROVE and SecEng clearance (SecEng PASS or PASS-with-notes; Low may mark N/A with rationale) must both be on the exact head before RTE; never in parallel. A Low PR merged by the GM as RTE's backup uses that same exact-head RTE PASS. the GM "does not merge own Delivery PRs as HITL" (`roles/gm-architect.md`). The `main` branch is protected by a ruleset requiring three checks: **Structure & Docs Validation**, **Requirements Trace Validation**, and **API Contract Checks** (see `docs/branch-protection.md`).
- **High tier:** two distinct humans is recommended guidance, not a gate (`constitution/03-cd-and-hitl.md`). Many projects do not need it. the owner's recorded concur remains required. Agent ≠ human. An RTE merge never counts as a human approval.
- Tagging is not merging. Tag and GitHub Release publication is owned by Release · RTE after merge, per `roles/release-rte.md` (deploy CI / workflows → High unless downgraded in writing at QAS; `constitution/03-cd-and-hitl.md` O2 list). A tag never substitutes for any gate. RTE owns release notes and tagging. A release that contains prod-risk tier changes (migrations, money/pricing/refunds, auth/permissions, deploy CI/workflows, prod secrets, privacy-boundary (O2)) is tagged only after the HITL's concur on that release; all other releases are tagged once RTE PASS is recorded. Publication is not part of the merge.
- RTE PASS runs **in parallel** with the owner's concur where concur is required (`constitution/03-cd-and-hitl.md` RTE placement; `constitution/01-round-table.md`). An RTE merge needs RTE PASS plus the required concur.

## 4. Gate checklist (RTE release check)

RTE checks each row against the **exact head SHA** in the packet. Any unchecked row = **HOLD** with the row named.

| # | Gate | PASS when | Source |
| --- | --- | --- | --- |
| G1 | **QAS verdict** | QAS independent review exists on the exact head with "APPROVE" in the body (posted as a GitHub **COMMENT** review — GitHub does not let the account that authored a PR post an APPROVE or REQUEST_CHANGES review on it, so QAS uses a COMMENT review); QAS actor ≠ implementer, distinguishable in GitHub |  `roles/qas.md`; `constitution/05-evidence-and-traceability.md` "Independence detectable" |
| G2 | **SecEng verdict** | SecEng PASS (or PASS-with-notes) exists on the exact head (Med, High, O2; Low may mark N/A with rationale); SecEng actor ≠ implementer, independent; QAS APPROVE and SecEng clearance (SecEng PASS or PASS-with-notes; Low may mark N/A with rationale) must both be on the exact head before RTE, never in parallel |  `roles/seceng.md`; `constitution/03-cd-and-hitl.md` "Decision pack minimum"; `roles/release-rte.md` |
| G3 | **CodeRabbit** | Review complete on the exact head; every actionable finding triaged **Fix / Accept / Waive** with a one-line reason; Fix items verified fixed on head | Fix/Accept/Waive taxonomy |
| G4 | **CI green** | All three required checks (`Structure & Docs Validation`, `Requirements Trace Validation`, `API Contract Checks`; see `docs/branch-protection.md`) green on exact head |  `.github/workflows/wave0-checks.yml`; `constitution/03-cd-and-hitl.md` "CI/CD path" |
| G5 | **Decision pack + HITL record** | Decision pack has the constitution/03 minimum (GitHub Issue, exact-head SHA/PR, evidence IDs, QAS + SecEng status: SecEng PASS or PASS-with-notes on the exact head, or Low-tier N/A with rationale; `SecEng: <review-id> PASS or PASS-with-notes at <exact head sha>` only when SecEng issues that status, otherwise Low records N/A with rationale; risk tier + O2 checklist, Ask). Ordinary Low merges that Release · RTE will execute, or that the GM executes as RTE's backup on that same exact-head RTE PASS: decision pack only; no per-PR owner concur and no D1 `hitl_delegate` record. Other paths: HITL record present — the owner's recorded concur, **or** (Low/D1 only, where that standing path is used) the standing `hitl_delegate` record (`constitution/05` D1 record with ADR-style accountability). High/O2/`constitution/` need the owner's recorded own-words concur; the standing delegation does not cover them. |  `constitution/03-cd-and-hitl.md` "Decision pack minimum"; `constitution/05-evidence-and-traceability.md` D1; `templates/delivery-bolt-brief.md` |
| G6 | **Trace** | PR body has a `Requirements:` line listing REQ IDs, and the GitHub Issue `#N` | `constitution/03-cd-and-hitl.md` PR body; `constitution/05-evidence-and-traceability.md`. Use `N/A` while `spec.md` has no REQ IDs |
| G7 | **Risk tier correct** | Tier matches the O2 list (pricing, refunds, auth, deploy CI / workflows, prod secrets, privacy-boundary crosses = **High** unless the owner/the GM downgrade **in writing**); SecEng actor present if Med/High/O2 |  `constitution/03-cd-and-hitl.md` "O2 high-risk default"; `templates/delivery-bolt-brief.md` header |
| G8 | **Docs match structure** | `README.md` and repo structure match what docs describe (no stale paths, required paths present, relative links resolve) | Partly automated  by `wave0-checks.yml` (required paths + relative links); human check |
| G9 | **Exit state + evidence** | GitHub Issue/PR shows "Approved for RTE"; portable evidence rows present (`evidence_id`, `runtime`, `exact_head`, `issue`, `actor`, `gate`, `req_ids`) |  `constitution/05-evidence-and-traceability.md` |

RTE verdict is posted as a single PR comment: `RTE PASS @ <sha>` or `RTE HOLD @ <sha> — G<n>: <reason>` (format). For a missing or stale SecEng verdict, use `RTE HOLD @ <sha> — G2: SecEng verdict missing or stale`.

## 5. Tier handling

Tier names are verbatim from `constitution/03-cd-and-hitl.md`: **Low**, **Med**, **High**, plus the **O2** high-risk default list. Release · RTE is **required** at Med, High, and O2. An RTE-executed merge always needs RTE PASS on the exact head (any tier). At Low, **Release · RTE** executes after RTE PASS, with **the GM** as backup on that same exact-head RTE PASS. RTE stays non-collapsible at Med+ (`constitution/03-cd-and-hitl.md` RTE placement; `constitution/02-safe-ai-dlc.md`; `roles/release-rte.md`). Every RTE check that needs a verdict **starts immediately when the packet arrives**; targets are measured packet → RTE verdict: **Low ≤5 min · Med ≤15 min · High/O2 ≤30 min**.

| Tier | Constitution behavior  | RTE release check | Target (packet → verdict) |
| --- | --- | --- | --- |
| **Low** (incl. HITL-delegated) | "Release · RTE merges after RTE PASS; no auto-merge (tests + evidence types met)"; human assignee still named. **Release · RTE** executes; **the GM** merges only as backup on that same exact-head RTE PASS. An RTE-executed Low merge needs RTE PASS on the exact head (`roles/release-rte.md`) | **RTE PASS** (RTE executes, or the GM as backup on that same PASS) | **≤5 min** |
| **Med** | "One human decision pack" | **Required**, immediate | **≤15 min** |
| **High** | Two distinct humans is recommended guidance, not a gate; the owner's recorded concur required; agent ≠ human | **Required**, immediate; full independence gates (QAS + SecEng) still apply (`roles/release-rte.md` stop rules) | **≤30 min** |
| **O2** | Always High unless the GM downgrades in writing at QAS (`constitution/03-cd-and-hitl.md`) | **Required**, immediate; RTE confirms the written downgrade link if tier < High | **≤30 min** (as High) |

Targets are RTE's own clock. Human steps (the owner's concur) and the merge are tracked by the stall rule (§8), not by these targets.

**Merge by tier**  `constitution/03-cd-and-hitl.md` "Who may execute a trunk merge". Exit state is recorded per `constitution/05-evidence-and-traceability.md` (who executed).

| Tier | Who may merge | Precondition for an RTE merge |
| --- | --- | --- |
| **Low** (incl. HITL-delegated) | Release · RTE executes after RTE PASS; the GM as backup on that same exact-head RTE PASS; the owner may merge a change they did not author | RTE-executed or GM-backup: the GM's QAS APPROVE + SecEng PASS (or PASS-with-notes; Low may mark N/A with rationale) + RTE PASS on exact head; RTE not the author. Nobody merges their own authored change. Exit: When the GM or Release · RTE executes a Low merge that has a D1 `hitl_delegate` record that names or covers the actual merge executor, the exit state is **MERGED (HITL-delegated)**. A GM delegation does not cover Release · RTE unless the record says so. When the owner executes the merge, it is **MERGED (HITL only)**, D1 or not. Without a D1 record that names or covers the executor, a GM or Release · RTE merge uses **MERGED (delegated to the GM or Release · RTE)** |
| **Med** | the GM, Release · RTE, or the owner | the GM's QAS APPROVE + SecEng PASS (or PASS-with-notes) + RTE PASS on exact head + the owner's decision-pack concur recorded; RTE not the author. |
| **High** | the GM, Release · RTE, or the owner | As Med, plus **the owner's recorded concur** (required). SecEng never N/A at High. Two distinct humans is recommended guidance, not a gate |
| **O2** | the GM, Release · RTE, or the owner | As High (O2 = High unless the GM downgrades in writing at QAS). SecEng never N/A at O2 |

Any PR touching `constitution/` needs the owner's recorded concur before an RTE merge, at any tier (`constitution/03-cd-and-hitl.md`).

RTE placement (`constitution/03-cd-and-hitl.md`) requires the RTE check at Med, High, and O2.

## 6. Overrides

- Only **the GM** or **the owner** may override an RTE HOLD, explicitly, with the **reason written on the PR**. — consistent with  "the owner/the GM downgrade in writing" (`constitution/03-cd-and-hitl.md`).
- An override never waives QAS or SecEng: both "**Never collapse**" (`constitution/02-safe-ai-dlc.md`), and SecEng's block is negative authority on that unit (`roles/seceng.md`).
- An override never substitutes for the owner's recorded concur at High. Two distinct humans is recommended guidance, not a gate.
- An override never lets a non-permitted agent merge, never lets RTE merge a change it authored, and never lets RTE merge High/O2 or `constitution/` changes without the owner's recorded concur.
- RTE cannot override its own HOLD by merging; a HOLD stands until cleared on a new head or overridden by the GM or the owner.
- The freeze gate (`Freeze-the-train`, verbatim from `constitution/03`) is not an RTE tool; it remains "Exception only (critical SecEng / prod incident)" (`constitution/03-cd-and-hitl.md`).

## 7. Tags and release notes (per merge)

 `constitution/03-cd-and-hitl.md`: "Tag from `main` when ready" and "Hotfixes — Branch from tag → fix → merge to `main` → re-tag".

 `roles/release-rte.md`: RTE owns release notes and tagging. A release that contains prod-risk tier changes (migrations, money/pricing/refunds, auth/permissions, deploy CI/workflows, prod secrets, privacy-boundary (O2)) is tagged only after the HITL's concur on that release; all other releases are tagged once RTE PASS is recorded. Product releases use SemVer tags (`vMAJOR.MINOR.PATCH`): after merge, Release · RTE tags the main merge SHA, and re-PASSes that SHA first if it differs from the PASSed PR head. The GitHub Release notes match the CHANGELOG entry. Per-merge `vYYYY.MM.DD-<shortsha>` tags are unchanged. Semver repos (this repo, safe-harness) are exempt from the per-merge calver tag. Their merges ride into the next semver release, and a semver bump needs the HITL's (owner's) concur. GM ruling of 2026-11-03. See [`roles/release-rte.md`](../roles/release-rte.md).

- **Publication is not a merge step.** Creating the tag and GitHub Release is owned by Release · RTE after merge, per `roles/release-rte.md`. It does not run as part of MERGED. This file does not set a publish SLA. Tagging/release automation is **deploy CI / workflows → O2 → High** unless the GM downgrades in writing at QAS (`constitution/03-cd-and-hitl.md`).
- **Tag scheme: `vYYYY.MM.DD-<shortsha>`** (date in America/New_York, 7-char merge SHA). Semver repos (this repo, safe-harness) are exempt from the per-merge calver tag. Their merges ride into the next semver release, and a semver bump needs the HITL's (owner's) concur. GM ruling of 2026-11-03. Product SemVer and publication: [`roles/release-rte.md`](../roles/release-rte.md).
- **Hotfix** under CD: the fix merges to `main` like any PR and gets its own new tag ("re-tag"); tags never move or get rewritten (`constitution/03-cd-and-hitl.md`)
- **Release notes** are drafted by RTE from the decision pack, requirements, and evidence (`roles/release-rte.md`). After merge, Release · RTE publishes a GitHub Release that contains:
  - PR title + link
  - Merge SHA
  - Risk tier (+ O2 items / written downgrade link if any)
  - GitHub Issue `#N` + REQ IDs (`Requirements:` line)
  - Exit state (`MERGED (HITL only)` / `MERGED (HITL-delegated)` / `MERGED (delegated to the GM or Release · RTE)`) and `merged_by`
  - Links: QAS APPROVE review, RTE PASS comment, HITL record (the owner concur or `constitution/05` D1 `hitl_delegate`) when that record is required for the path (an ordinary Low RTE-executed merge with neither record is valid), and any override reason

## 8. Morning roll and stall rule

The morning roll is Ops · CoS reading the **live queue**, not a schedule.

The GitHub repository (Issues and PRs) is the source of truth (`constitution/05-evidence-and-traceability.md`). Issues track work items; they are not approval or concur evidence, which stays in the recorded reviews and concur records. The issue tracker is optional archive; it is not the record.

| Queue | Shows | Source of truth |
| --- | --- | --- |
| Packets awaiting check | PRs with a ready packet and no RTE verdict on that head | PR comments |
| HOLDs | `RTE HOLD @ <sha> — G<n>` uncleared, and who owns the fix | PR comments + GitHub Issue |
| the owner concurrence queue | PRs requiring the owner's recorded concur (`constitution/` at any tier; High; O2) with RTE PASS waiting on the owner | Ops · CoS queue + GitHub Issue/PR |
| Awaiting merge | "Ready for HITL" with no merge | GitHub Issue/PR |
| Tag / Release publication (after merge) | Owned by Release · RTE after merge, per `roles/release-rte.md` — not a per-merge queue of this flow | GitHub Release / tag on `main` |
| Stalls | Anything past the stall thresholds below | Derived |

**Stall rule — 2× the tier target, in minutes.**

A packet with **no RTE verdict** at 2× the tier target (measured from packet arrival) escalates **to the GM** as a priority message.

| Tier | RTE target (§5) | Escalate to the GM at |
| --- | --- | --- |
| Low | ≤5 min | **10 min** |
| Med | ≤15 min | **30 min** |
| High / O2 | ≤30 min | **60 min** |

Every other stall point — same 2× rule, in minutes:

| Stall point | Clock starts | Escalate at | To |
| --- | --- | --- | --- |
| HOLD unanswered (no new head and no written response) | `RTE HOLD` comment posted | 2× tier target: Low 10 / Med 30 / High·O2 60 min | the GM (priority message); Delivery · Lead copied |
| the owner concurrence pending (`constitution/` at any tier; High; O2) | RTE PASS posted | 2× tier target: Low 10 / Med 30 / High·O2 60 min | Ops · CoS surfaces in the owner concurrence queue (Ops escalates per §2; never the owner-direct unless the owner in-thread) |
| "Ready for HITL" with no merge | Applicable gates for that path are met | 2× tier target: Low 10 / Med 30 / High·O2 60 min | the GM (priority message) |

Tag and GitHub Release publication is owned by Release · RTE after merge, per `roles/release-rte.md`. It is not a per-merge stall of this flow.

- Every escalation is logged twice: a comment on the PR, plus one line in §9 Escalation log below. Ops · CoS rolls them up in its Monday aggregate. This is logging only and not part of the stall rule. 
- Clocks run outside working hours; escalations still fire as priority messages.

The weekly look back is **Ops · CoS's Monday aggregate** (Ops-owned; this file does not define it). Release flow feeds it data (cycle time, QAS/CodeRabbit rounds, stalls); it never gates or batches a release.


## 9. Escalation log

One line per escalation, newest last: `YYYY-MM-DD HH:MM ET · PR #<n> @ <shortsha> · <stall point / BLOCK> · escalated to <the GM|the owner> · <resolution>`. The matching PR comment is the record of truth; this log is the index Ops · CoS rolls up on Mondays.

_(no entries yet)_
