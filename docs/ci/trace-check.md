# Trace-check CI

Workflow: [`.github/workflows/trace-check.yml`](../../.github/workflows/trace-check.yml).  
Checker: [`trace/check.sh`](../../trace/check.sh). Schema: [`trace/schema.md`](../../trace/schema.md).

## When it is blocking

Trace-check is **blocking** when both are true:

1. `spec.md` contains at least one `REQ-<CMP>-NNN` ID
2. The CODEOWNED marker file `trace/.blocking` exists

Until both are true, validation findings are **warn-only** (exit 0). Structural failures still fail the job in any mode: missing `yq`, invalid or multi-document `trace/trace-map.yaml`, owner-identity check, invalid requirements count, and the fixture-test steps.

## What it checks

- Trace map YAML and requirement fields by state
- Spec REQ ↔ trace-map reconciliation
- Empty map fails in blocking mode
- `requirements/*.yaml` registry (when present)
- PR body `Requirements:` line (when Placed REQs or spec REQ IDs exist)
- Commit trailers `Req:` over the PR or push range
- Evidence rows under `prove/` (with a warn-only allowlist for frozen Wave 1 history)
- Source anchors in `spec.md` / `intent.md`

### `Requirements:` and `Req:` rules

| Condition | PR `Requirements:` | Commit `Req:` |
| --- | --- | --- |
| `spec.md` has zero REQ IDs | Bare `N/A` allowed (flagged) | `N/A (bootstrap)` allowed (flagged); bare `N/A` rejected |
| `spec.md` has any REQ ID | Real `REQ-…` IDs required; `N/A` rejected | Real `REQ-…` IDs required; `N/A` and `N/A (bootstrap)` rejected |

## Workflow security

- `permissions: contents: read`
- No secrets; no `pull_request_target`
- Checkout uses `fetch-depth: 0` so trailer scanning can walk the commit range
- Event fields (`EVENT_NAME`, `PR_BODY`, `BASE_SHA`, `HEAD_SHA`) are passed only via `env:` — never interpolate `${{ github.event.* }}` into `run:` lines
- On `pull_request`, `HEAD_SHA` is the PR head commit (`github.event.pull_request.head.sha`), not the synthetic merge ref. Trailer scan uses `git rev-list --no-merges` so merge commits are not flagged for a missing `Req:`

## Local runs

```bash
bash trace/check.sh
bash trace/fixtures/run.sh
bash trace/test-fixtures.sh
```

Fixture trees set `SKIP_COMMIT_TRAILERS=1` unless the case under test supplies `BASE_SHA` / `HEAD_SHA`.
