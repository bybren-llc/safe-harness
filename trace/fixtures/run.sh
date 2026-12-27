#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# SPDX-FileCopyrightText: 2026 ByBren, LLC
# Run trace-check fixtures. See trace/fixtures/README.md.
set -u
set -o pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
CHECK="$ROOT/trace/check.sh"

pass_ok=0
pass_bad=0
fail_ok=0
fail_bad=0

echo "Checker: $CHECK"
echo ""

for d in "$HERE"/pass/*; do
  [[ -d "$d" ]] || continue
  name="$(basename "$d")"
  echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
  echo "PASS $name (FORCE_BLOCKING=1)"
  echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
  if [[ "$name" == "empty-req-ids-cell" ]]; then
    out="$(FORCE_BLOCKING=1 SKIP_COMMIT_TRAILERS=1 EVENT_NAME=pull_request bash "$CHECK" "$d" 2>&1)" && rc=0 || rc=$?
    printf '%s\n' "$out"
    if [[ "$rc" -eq 0 ]] \
      && grep -Fq 'evidence row' <<<"$out" \
      && ! grep -Fq 'missing exact_head' <<<"$out" \
      && ! grep -Fq 'missing actor' <<<"$out"; then
      echo "→ OK (exit 0; empty req_ids stayed positional)"
      pass_ok=$((pass_ok + 1))
    else
      echo "→ NOT OK (expected exit 0 and no field-shift diagnostics)"
      pass_bad=$((pass_bad + 1))
    fi
  elif FORCE_BLOCKING=1 SKIP_COMMIT_TRAILERS=1 EVENT_NAME=pull_request bash "$CHECK" "$d"; then
    echo "→ OK (exit 0)"
    pass_ok=$((pass_ok + 1))
  else
    echo "→ NOT OK (expected exit 0)"
    pass_bad=$((pass_bad + 1))
  fi
  echo ""
done

for d in "$HERE"/fail/*; do
  [[ -d "$d" ]] || continue
  name="$(basename "$d")"
  echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
  echo "FAIL $name (FORCE_BLOCKING=1)"
  echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
  if [[ "$name" == "empty-evidence-cell" ]]; then
    out="$(FORCE_BLOCKING=1 SKIP_COMMIT_TRAILERS=1 EVENT_NAME=pull_request bash "$CHECK" "$d" 2>&1)" && rc=0 || rc=$?
    printf '%s\n' "$out"
    if [[ "$rc" -ne 0 ]] && grep -Fq 'missing exact_head' <<<"$out"; then
      echo "→ OK (exit 1; missing exact_head)"
      fail_ok=$((fail_ok + 1))
    else
      echo "→ NOT OK (expected exit 1 and 'missing exact_head')"
      fail_bad=$((fail_bad + 1))
    fi
  elif [[ "$name" == "non-utf8-prove" ]]; then
    out="$(FORCE_BLOCKING=1 SKIP_COMMIT_TRAILERS=1 EVENT_NAME=pull_request bash "$CHECK" "$d" 2>&1)" && rc=0 || rc=$?
    printf '%s\n' "$out"
    if [[ "$rc" -ne 0 ]] \
      && grep -Fq 'prove/latin1.md: evidence-table extractor failed' <<<"$out" \
      && ! grep -Fq 'Trace check passed' <<<"$out"; then
      echo "→ OK (exit 1; extractor named latin1.md; no pass line)"
      fail_ok=$((fail_ok + 1))
    else
      echo "→ NOT OK (expected exit 1, named latin1.md, and no pass line)"
      fail_bad=$((fail_bad + 1))
    fi
  elif [[ "$name" == "empty-actor-req-ids-cell" ]]; then
    out="$(FORCE_BLOCKING=1 SKIP_COMMIT_TRAILERS=1 EVENT_NAME=pull_request bash "$CHECK" "$d" 2>&1)" && rc=0 || rc=$?
    printf '%s\n' "$out"
    if [[ "$rc" -ne 0 ]] \
      && grep -Fq 'missing actor' <<<"$out" \
      && ! grep -Fq 'missing exact_head' <<<"$out" \
      && ! grep -Fq 'Trace check passed' <<<"$out"; then
      echo "→ OK (exit 1; missing actor only; no pass line)"
      fail_ok=$((fail_ok + 1))
    else
      echo "→ NOT OK (expected exit 1, missing actor only, and no pass line)"
      fail_bad=$((fail_bad + 1))
    fi
  elif FORCE_BLOCKING=1 SKIP_COMMIT_TRAILERS=1 EVENT_NAME=pull_request bash "$CHECK" "$d"; then
    echo "→ NOT OK (expected exit 1)"
    fail_bad=$((fail_bad + 1))
  else
    echo "→ OK (exit 1)"
    fail_ok=$((fail_ok + 1))
  fi
  echo ""
done

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "WARN-ONLY fail/missing-components (no FORCE_BLOCKING)"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
WARN_OK=0
if SKIP_COMMIT_TRAILERS=1 EVENT_NAME=pull_request bash "$CHECK" "$HERE/fail/missing-components"; then
  echo "→ OK (warn-only exit 0)"
  WARN_OK=1
else
  echo "→ NOT OK (warn-only should exit 0)"
fi
echo ""

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "WARN-ONLY fail/empty-evidence-cell (no FORCE_BLOCKING)"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
WARN_EMPTY_OK=0
out="$(SKIP_COMMIT_TRAILERS=1 EVENT_NAME=pull_request bash "$CHECK" "$HERE/fail/empty-evidence-cell" 2>&1)" && rc=0 || rc=$?
printf '%s\n' "$out"
if [[ "$rc" -eq 0 ]] && grep -Fq 'missing exact_head' <<<"$out"; then
  echo "→ OK (warn-only exit 0; missing exact_head)"
  WARN_EMPTY_OK=1
else
  echo "→ NOT OK (warn-only should exit 0 and report missing exact_head)"
fi
echo ""

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "WARN-ONLY fail/non-utf8-prove (no FORCE_BLOCKING)"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
WARN_UTF8_OK=0
out="$(SKIP_COMMIT_TRAILERS=1 EVENT_NAME=pull_request bash "$CHECK" "$HERE/fail/non-utf8-prove" 2>&1)" && rc=0 || rc=$?
printf '%s\n' "$out"
if [[ "$rc" -eq 0 ]] \
  && grep -Fq 'prove/latin1.md: evidence-table extractor failed' <<<"$out" \
  && ! grep -Fq 'Trace check passed' <<<"$out"; then
  echo "→ OK (warn-only exit 0; named latin1.md; no pass line)"
  WARN_UTF8_OK=1
else
  echo "→ NOT OK (warn-only should exit 0, name latin1.md, and not print pass)"
fi
echo ""

# --- Blocking auto-detect (.blocking + REQ IDs) ---
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "BLOCKING auto-detect fail/empty-map-blocking (has .blocking + REQ IDs)"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
BLOCK_AUTO_OK=0
out="$(SKIP_COMMIT_TRAILERS=1 EVENT_NAME=pull_request bash "$CHECK" "$HERE/fail/empty-map-blocking" 2>&1)" && rc=0 || rc=$?
printf '%s\n' "$out"
if [[ "$rc" -ne 0 ]] \
  && grep -Fq 'trace-check is BLOCKING' <<<"$out" \
  && ! grep -Fq 'WARN-ONLY' <<<"$out"; then
  echo "→ OK (exit 1; auto-blocking from .blocking + REQ IDs)"
  BLOCK_AUTO_OK=1
else
  echo "→ NOT OK (expected exit 1 and BLOCKING mode without FORCE_BLOCKING)"
fi
echo ""

# --- Commit trailer scanning (temp git repos) ---
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "Commit trailer scanning"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
TRAILER_OK=0
TRAILER_BAD=0

make_trailer_repo() {
  local dest="$1"
  local spec_mode="$2" # with-reqs | no-reqs
  local trailer_line="$3"
  rm -rf "$dest"
  mkdir -p "$dest/trace" "$dest/arch" "$dest/.github"
  cp "$ROOT/.github/harness.yml" "$dest/.github/harness.yml"
  cat > "$dest/arch/components.yaml" <<'EOF'
components:
  - id: ARC-CON
    name: Constitution
EOF
  if [[ "$spec_mode" == "with-reqs" ]]; then
    cat > "$dest/spec.md" <<'EOF'
# Specification

## Source of truth

REQ-CON-001 the repository is the source of truth.
EOF
    cat > "$dest/trace/trace-map.yaml" <<'EOF'
requirements:
  - id: REQ-CON-001
    component: ARC-CON
    state: Placed
    title: Repo is source of truth
    source: spec.md#source-of-truth
    exit_criterion: |
      Fixture exits 0
    metric: M6
    description: |
      Fixture placed requirement
evidence:
  - evidence_id: fixture-ev-001
    runtime: local
    exact_head: 0000000000000000000000000000000000000001
    issue: "#7"
    actor: Delivery · Lead
    gate: Implement → Ready for QAS
    req_ids:
      - REQ-CON-001
EOF
    printf 'Requirements: REQ-CON-001\n' > "$dest/.pr-body"
    touch "$dest/trace/.blocking"
  else
    cat > "$dest/spec.md" <<'EOF'
# Specification

## Overview

No REQ IDs yet.
EOF
    cat > "$dest/trace/trace-map.yaml" <<'EOF'
requirements: []
evidence: []
EOF
    printf 'Requirements: N/A\n' > "$dest/.pr-body"
  fi
  (
    cd "$dest"
    git init -q
    git config user.email "fixture@example.com"
    git config user.name "Fixture"
    git add -A
    git commit -q -m "base commit"
    BASE="$(git rev-parse HEAD)"
    echo "note" > note.txt
    git add note.txt
    if [[ -n "$trailer_line" ]]; then
      git commit -q -m "change

${trailer_line}"
    else
      git commit -q -m "change without trailer"
    fi
    HEAD="$(git rev-parse HEAD)"
    printf '%s\n' "$BASE" > .base-sha
    printf '%s\n' "$HEAD" > .head-sha
  )
}

TMP_TRAILER="$(mktemp -d /tmp/trace-trailer-XXXXXX)"
trap 'rm -rf "$TMP_TRAILER"' EXIT

# 1) Valid Req: REQ-... with REQs in spec → pass
make_trailer_repo "$TMP_TRAILER/valid-req" with-reqs "Req: REQ-CON-001"
out="$(FORCE_BLOCKING=1 EVENT_NAME=pull_request \
  BASE_SHA="$(cat "$TMP_TRAILER/valid-req/.base-sha")" \
  HEAD_SHA="$(cat "$TMP_TRAILER/valid-req/.head-sha")" \
  bash "$CHECK" "$TMP_TRAILER/valid-req" 2>&1)" && rc=0 || rc=$?
printf '%s\n' "$out"
if [[ "$rc" -eq 0 ]] && grep -Fq 'Req: trailer present' <<<"$out"; then
  echo "→ OK valid Req: REQ-CON-001"
  TRAILER_OK=$((TRAILER_OK + 1))
else
  echo "→ NOT OK valid Req: REQ-CON-001"
  TRAILER_BAD=$((TRAILER_BAD + 1))
fi
echo ""

# 2) Req: N/A when spec has REQ IDs → fail
make_trailer_repo "$TMP_TRAILER/na-with-reqs" with-reqs "Req: N/A"
out="$(FORCE_BLOCKING=1 EVENT_NAME=pull_request \
  BASE_SHA="$(cat "$TMP_TRAILER/na-with-reqs/.base-sha")" \
  HEAD_SHA="$(cat "$TMP_TRAILER/na-with-reqs/.head-sha")" \
  bash "$CHECK" "$TMP_TRAILER/na-with-reqs" 2>&1)" && rc=0 || rc=$?
printf '%s\n' "$out"
if [[ "$rc" -ne 0 ]] && grep -Fq 'Req: N/A — not allowed once spec.md has REQ IDs' <<<"$out"; then
  echo "→ OK reject Req: N/A when REQs exist"
  TRAILER_OK=$((TRAILER_OK + 1))
else
  echo "→ NOT OK reject Req: N/A when REQs exist"
  TRAILER_BAD=$((TRAILER_BAD + 1))
fi
echo ""

# 3) Req: N/A (bootstrap) when spec has zero REQ IDs → pass + flag
make_trailer_repo "$TMP_TRAILER/bootstrap" no-reqs "Req: N/A (bootstrap)"
out="$(EVENT_NAME=pull_request \
  BASE_SHA="$(cat "$TMP_TRAILER/bootstrap/.base-sha")" \
  HEAD_SHA="$(cat "$TMP_TRAILER/bootstrap/.head-sha")" \
  bash "$CHECK" "$TMP_TRAILER/bootstrap" 2>&1)" && rc=0 || rc=$?
printf '%s\n' "$out"
if [[ "$rc" -eq 0 ]] \
  && grep -Fq 'Req: N/A (bootstrap)' <<<"$out" \
  && grep -Fq 'flagged while spec.md has no REQ IDs' <<<"$out"; then
  echo "→ OK accept+flag Req: N/A (bootstrap) with zero REQs"
  TRAILER_OK=$((TRAILER_OK + 1))
else
  echo "→ NOT OK accept+flag Req: N/A (bootstrap)"
  TRAILER_BAD=$((TRAILER_BAD + 1))
fi
echo ""

# 4) Merge commit without Req: trailer is skipped (--no-merges)
make_trailer_repo "$TMP_TRAILER/merge-skip" with-reqs "Req: REQ-CON-001"
(
  cd "$TMP_TRAILER/merge-skip"
  BASE="$(cat .base-sha)"
  git checkout -q -b side
  echo "side" > side.txt
  git add side.txt
  git commit -q -m "side change

Req: REQ-CON-001"
  git checkout -q -
  git merge -q --no-ff side -m "Merge branch 'side'"
  HEAD="$(git rev-parse HEAD)"
  printf '%s\n' "$BASE" > .base-sha
  printf '%s\n' "$HEAD" > .head-sha
)
out="$(FORCE_BLOCKING=1 EVENT_NAME=pull_request \
  BASE_SHA="$(cat "$TMP_TRAILER/merge-skip/.base-sha")" \
  HEAD_SHA="$(cat "$TMP_TRAILER/merge-skip/.head-sha")" \
  bash "$CHECK" "$TMP_TRAILER/merge-skip" 2>&1)" && rc=0 || rc=$?
printf '%s\n' "$out"
if [[ "$rc" -eq 0 ]] \
  && grep -Fq 'Req: trailer present' <<<"$out" \
  && ! grep -Fq 'missing Req: trailer' <<<"$out"; then
  echo "→ OK merge commit without Req: skipped"
  TRAILER_OK=$((TRAILER_OK + 1))
else
  echo "→ NOT OK merge commit without Req: should be skipped"
  TRAILER_BAD=$((TRAILER_BAD + 1))
fi
echo ""

# 5) Non-merge commit without Req: trailer still fails
make_trailer_repo "$TMP_TRAILER/missing-trailer" with-reqs ""
out="$(FORCE_BLOCKING=1 EVENT_NAME=pull_request \
  BASE_SHA="$(cat "$TMP_TRAILER/missing-trailer/.base-sha")" \
  HEAD_SHA="$(cat "$TMP_TRAILER/missing-trailer/.head-sha")" \
  bash "$CHECK" "$TMP_TRAILER/missing-trailer" 2>&1)" && rc=0 || rc=$?
printf '%s\n' "$out"
if [[ "$rc" -ne 0 ]] && grep -Fq 'missing Req: trailer (spec.md has REQ IDs)' <<<"$out"; then
  echo "→ OK non-merge missing Req: still fails"
  TRAILER_OK=$((TRAILER_OK + 1))
else
  echo "→ NOT OK non-merge missing Req: should fail"
  TRAILER_BAD=$((TRAILER_BAD + 1))
fi
echo ""

# 6) Multiple Req: trailers on one commit (comma separator; no NUL strip warning)
make_trailer_repo "$TMP_TRAILER/multi-req" with-reqs "Req: REQ-CON-001"
(
  cd "$TMP_TRAILER/multi-req"
  BASE="$(cat .base-sha)"
  echo "more" > more.txt
  git add more.txt
  git commit -q -m "multi trailer change

Req: REQ-CON-001
Req: REQ-CON-001"
  HEAD="$(git rev-parse HEAD)"
  printf '%s\n' "$BASE" > .base-sha
  printf '%s\n' "$HEAD" > .head-sha
)
out="$(FORCE_BLOCKING=1 EVENT_NAME=pull_request \
  BASE_SHA="$(cat "$TMP_TRAILER/multi-req/.base-sha")" \
  HEAD_SHA="$(cat "$TMP_TRAILER/multi-req/.head-sha")" \
  bash "$CHECK" "$TMP_TRAILER/multi-req" 2>&1)" && rc=0 || rc=$?
printf '%s\n' "$out"
if [[ "$rc" -eq 0 ]] \
  && grep -Fq 'Req: trailer present' <<<"$out" \
  && ! grep -Fq 'warning: command substitution: ignored null byte' <<<"$out"; then
  echo "→ OK multiple Req: trailers (no NUL warning)"
  TRAILER_OK=$((TRAILER_OK + 1))
else
  echo "→ NOT OK multiple Req: trailers"
  TRAILER_BAD=$((TRAILER_BAD + 1))
fi
echo ""

# 7) Unknown REQ ID in trailer: error, and no ok "trailer present"
make_trailer_repo "$TMP_TRAILER/bad-req-id" with-reqs "Req: REQ-ZZZ-999"
out="$(FORCE_BLOCKING=1 EVENT_NAME=pull_request \
  BASE_SHA="$(cat "$TMP_TRAILER/bad-req-id/.base-sha")" \
  HEAD_SHA="$(cat "$TMP_TRAILER/bad-req-id/.head-sha")" \
  bash "$CHECK" "$TMP_TRAILER/bad-req-id" 2>&1)" && rc=0 || rc=$?
printf '%s\n' "$out"
if [[ "$rc" -ne 0 ]] \
  && grep -Fq 'Req: lists REQ-ZZZ-999 which is not in the trace map' <<<"$out" \
  && ! grep -Fq 'Req: trailer present' <<<"$out"; then
  echo "→ OK unknown Req ID errors without ok present"
  TRAILER_OK=$((TRAILER_OK + 1))
else
  echo "→ NOT OK unknown Req ID should error without ok present"
  TRAILER_BAD=$((TRAILER_BAD + 1))
fi
echo ""

# 8) Prefix-mismatch: REQ-CON-0010 must not match as REQ-CON-001
make_trailer_repo "$TMP_TRAILER/prefix-mismatch" with-reqs "Req: REQ-CON-0010"
out="$(FORCE_BLOCKING=1 EVENT_NAME=pull_request \
  BASE_SHA="$(cat "$TMP_TRAILER/prefix-mismatch/.base-sha")" \
  HEAD_SHA="$(cat "$TMP_TRAILER/prefix-mismatch/.head-sha")" \
  bash "$CHECK" "$TMP_TRAILER/prefix-mismatch" 2>&1)" && rc=0 || rc=$?
printf '%s\n' "$out"
if [[ "$rc" -ne 0 ]] \
  && grep -Fq 'malformed REQ token: REQ-CON-0010' <<<"$out" \
  && ! grep -Fq 'Req: trailer present' <<<"$out"; then
  echo "→ OK reject REQ-CON-0010 prefix mismatch"
  TRAILER_OK=$((TRAILER_OK + 1))
else
  echo "→ NOT OK REQ-CON-0010 should be rejected as malformed"
  TRAILER_BAD=$((TRAILER_BAD + 1))
fi
echo ""

# 9) Body-text Req: standalone ^Req: line mid-body must NOT satisfy trailer check
make_trailer_repo "$TMP_TRAILER/body-req" with-reqs "Req: REQ-CON-001"
(
  cd "$TMP_TRAILER/body-req"
  BASE="$(cat .base-sha)"
  echo "body" > body.txt
  git add body.txt
  git commit -q -m "body text Req mention

Req: REQ-CON-001

This paragraph is prose after a standalone Req: line so it is not a trailer.

Signed-off-by: Fixture <fixture@example.com>"
  HEAD="$(git rev-parse HEAD)"
  printf '%s\n' "$BASE" > .base-sha
  printf '%s\n' "$HEAD" > .head-sha
)
out="$(FORCE_BLOCKING=1 EVENT_NAME=pull_request \
  BASE_SHA="$(cat "$TMP_TRAILER/body-req/.base-sha")" \
  HEAD_SHA="$(cat "$TMP_TRAILER/body-req/.head-sha")" \
  bash "$CHECK" "$TMP_TRAILER/body-req" 2>&1)" && rc=0 || rc=$?
printf '%s\n' "$out"
if [[ "$rc" -ne 0 ]] \
  && grep -Fq 'missing Req: trailer (spec.md has REQ IDs)' <<<"$out"; then
  echo "→ OK body-text Req: does not satisfy trailer check"
  TRAILER_OK=$((TRAILER_OK + 1))
else
  echo "→ NOT OK body-text Req: should fail as missing trailer"
  TRAILER_BAD=$((TRAILER_BAD + 1))
fi
echo ""

# 10) Req: N/A alongside a valid Req: trailer → reject N/A even when paired
make_trailer_repo "$TMP_TRAILER/na-with-valid" with-reqs "Req: N/A
Req: REQ-CON-001"
out="$(FORCE_BLOCKING=1 EVENT_NAME=pull_request \
  BASE_SHA="$(cat "$TMP_TRAILER/na-with-valid/.base-sha")" \
  HEAD_SHA="$(cat "$TMP_TRAILER/na-with-valid/.head-sha")" \
  bash "$CHECK" "$TMP_TRAILER/na-with-valid" 2>&1)" && rc=0 || rc=$?
printf '%s\n' "$out"
if [[ "$rc" -ne 0 ]] \
  && grep -Fq 'Req: N/A — not allowed once spec.md has REQ IDs' <<<"$out" \
  && ! grep -Fq 'Req: trailer present' <<<"$out"; then
  echo "→ OK reject Req: N/A even when paired with valid Req:"
  TRAILER_OK=$((TRAILER_OK + 1))
else
  echo "→ NOT OK Req: N/A + valid Req: should still reject N/A"
  TRAILER_BAD=$((TRAILER_BAD + 1))
fi
echo ""

# 11) Fail-closed: unresolvable BASE_SHA on pull_request must error (not warn-and-pass)
make_trailer_repo "$TMP_TRAILER/bad-base" with-reqs "Req: REQ-CON-001"
out="$(FORCE_BLOCKING=1 EVENT_NAME=pull_request \
  BASE_SHA="aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa" \
  HEAD_SHA="$(cat "$TMP_TRAILER/bad-base/.head-sha")" \
  bash "$CHECK" "$TMP_TRAILER/bad-base" 2>&1)" && rc=0 || rc=$?
printf '%s\n' "$out"
if [[ "$rc" -ne 0 ]] \
  && grep -Fq 'BASE_SHA not resolvable in this clone; cannot scan commit trailers' <<<"$out" \
  && ! grep -Fq 'skipping trailer scan' <<<"$out"; then
  echo "→ OK fail-closed on unresolvable BASE_SHA in CI"
  TRAILER_OK=$((TRAILER_OK + 1))
else
  echo "→ NOT OK unresolvable BASE_SHA must fail-closed in CI"
  TRAILER_BAD=$((TRAILER_BAD + 1))
fi
echo ""

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "Fixture summary"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "pass: $pass_ok ok, $pass_bad unexpected fail"
echo "fail: $fail_ok ok, $fail_bad unexpected pass"
echo "warn-only still exits 0: $WARN_OK"
echo "warn-only empty-evidence-cell: $WARN_EMPTY_OK"
echo "warn-only non-utf8-prove: $WARN_UTF8_OK"
echo "blocking auto-detect: $BLOCK_AUTO_OK"
echo "commit trailers: $TRAILER_OK ok, $TRAILER_BAD unexpected"
echo ""

if [[ "$pass_bad" -eq 0 && "$fail_bad" -eq 0 && "$WARN_OK" -eq 1 && "$WARN_EMPTY_OK" -eq 1 && "$WARN_UTF8_OK" -eq 1 && "$BLOCK_AUTO_OK" -eq 1 && "$TRAILER_BAD" -eq 0 && "$TRAILER_OK" -eq 11 ]]; then
  echo "✅ All fixtures behaved as expected"
  exit 0
fi
echo "❌ Fixture suite failed"
exit 1
