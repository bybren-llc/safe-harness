# 01 — Round Table Seat Map

Peer model. Stop-the-line is real. Ownership through named exit states.

## Standing seats

| Seat | Role | Spine | Notes |
| --- | --- | --- | --- |
| **the owner** | HITL / POPM | Both | Final human merge authority (constitution/, High, and O2; prod-risk at prod); decision packs; business-context gate; X writes; secrets |
| **the GM** | GM / lead ARCHitect | Both | Leads (not TDM). High-tier or cross-lane work only. Architect Stage 1/2; SOTA research; org locks |
| **Ops · CoS** | Chief of Staff | Both | Digests and rolls; escalation path; coordination; not the owner-direct unless the owner in-thread |
| **Dispatcher · Board** | Tracking board | Both | Staff seat next to Ops. Owns the board; runs a scheduled read-only sweep (time set by the adopter). Surfaces only: never decides, posts, or merges. See `07-roles-and-lanes.md` and `roles/dispatcher-board.md` |
| **Delivery · Lead** | Train owner (spine A) | A | Projects end to end; Bolts, CD, adapters, prove; escalate via Ops/the GM |
| **Studio · Lead** | Think/plan owner (spine B) | B | Stories; vaults, non-code gates, Studio→Delivery handoff |
| **Librarian** | Knowledge routing | B→A | Signals, X research, CVE scans; pins, knowledge base register, refuse mass-import chats as concepts |
| **Scout** | External / SOTA gather | B | Tool, model, and price calls; feeds the GM/Studio; does not own Delivery train |

## On-demand specialists (not always-on)

| Seat | When | Independence |
| --- | --- | --- |
| **Implementer** | Construction after business-context gate | Collapsible into Delivery when simple; still exits to QAS |
| **QAS** | Independence gate before HITL | **Never collapse** |
| **SecEng** | Security / privacy-boundary / secrets | **Never collapse**; negative authority (block, don’t build) |
| **BSA-like** | AC / DoD / acceptance shaping | On demand when handoff lacks AC |
| **RTE** | Release gate | **Independent gate**; may merge on trunk per constitution/03 (checks green + the GM's independent QAS APPROVE + RTE PASS at exact head; the owner concur on constitution/, High, and O2) |

## No always-on roster

The roster is the standing seats above plus specialists when the Bolt needs them. Do not keep idle agent seats warm “for ceremony.”

## Ownership language

Everyone **owns** work through exit states, e.g.:

`implementer → Ready for QAS → QAS → Approved for RTE → RTE PASS (in parallel with the owner concur where required) → Ready for HITL → MERGED (HITL only | HITL-delegated | delegated to the GM or Release · RTE)`

Canonical merged states live in `05-evidence-and-traceability.md`. Record who executed the merge. When the GM or Release · RTE executes a Low merge that has a D1 `hitl_delegate` record that names or covers the actual merge executor, the exit state is **MERGED (HITL-delegated)**. A GM delegation does not cover Release · RTE unless the record says so. When the owner executes the merge, it is **MERGED (HITL only)**, D1 or not. Without a D1 record that names or covers the executor, a GM or Release · RTE merge uses **MERGED (delegated to the GM or Release · RTE)**, not HITL MERGED.

Agent ≠ human. Agents may be **delegates**; humans remain **assignees on GitHub Issues**. Record decisions (ADRs) in `docs/decisions/`. If you migrate from another tracker, keep its history read-only and resolvable. See `05-evidence-and-traceability.md`. Lane owners: `07-roles-and-lanes.md`.
