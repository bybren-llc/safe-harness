## Requirements

Requirements: REQ-CMP-NNN list (replace this line)

<!-- Replace the line above with real IDs: `Requirements: REQ-<CMP>-NNN, REQ-<CMP>-MMM`. Never invent IDs. The unedited placeholder is not a valid value. Bare `Requirements: N/A` is only for the rare case where spec.md still has zero REQ IDs (bootstrap); once any REQ ID exists, N/A is rejected by trace-check.

Commit trailers: every commit needs `Req: REQ-<CMP>-NNN` once spec.md has REQ IDs. While spec.md has zero REQ IDs, use `Req: N/A (bootstrap)` (accepted and flagged). Bare `Req: N/A` is rejected. Trace-check scans both the PR Requirements: line and commit Req: trailers. -->

## Risk tier

- [ ] Low
- [ ] Medium
- [ ] High

### O2 checklist

Defaults to High unless the GM downgrades in writing at QAS (`constitution/03-cd-and-hitl.md`).

- [ ] Pricing
- [ ] Refunds
- [ ] Auth
- [ ] Deploy CI / workflows
- [ ] Prod secrets
- [ ] Privacy-boundary crosses
- [ ] None

## Evidence (`constitution/05` fields)

| evidence_id | runtime | exact_head | issue | actor | gate | req_ids |
| --- | --- | --- | --- | --- | --- | --- |
| | | | | | | |

## Exact head

SHA under review:

The final reviewed head is recorded in the QAS review and the squash-merge body.

## Refs

Refs #N

## needs-owner-concur — human owner's recorded own-words concur

- [ ] This PR needs the human owner's recorded own-words concur at the exact head (`constitution/`, High, or O2). Apply the `needs-owner-concur` label.

## Gate status

| Gate | Status | Notes |
| --- | --- | --- |
| QAS | pending | Independent; never the implementer. COMMENT review at exact head. |
| SecEng | pending / N/A (Low only; rationale required) | High/O2: never N/A and cannot be waived. |
| RTE | pending | Per `roles/release-rte.md`. PASS on the exact head when RTE executes. |

After QAS APPROVE, head is frozen: no commits, pushes, or title or body edits unless the reviewing seat explicitly asks.
