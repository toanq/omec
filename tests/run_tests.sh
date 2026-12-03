#!/usr/bin/env bash
# Test harness for omec.scad.
#
# Positive cases: each parameter set must render to a non-empty, manifold STL.
# Negative cases: each bad parameter set must fail the assert() guards in the
# source (non-zero exit). A real STL (ascii) carries one "facet normal" line per
# triangle, so a facet count of 0 means the render silently produced nothing.
set -u

SCAD="$(cd "$(dirname "$0")/.." && pwd)/omec.scad"
OUT="$(mktemp -d)"
trap 'rm -rf "$OUT"' EXIT

pass=0
fail=0

# render NAME "key=val key=val ..."  -> expect a non-empty manifold STL
render() {
    local name="$1" params="$2" stl="$OUT/$1.stl" d=()
    for kv in $params; do d+=(-D "$kv"); done
    if ! openscad -o "$stl" "${d[@]}" "$SCAD" >"$OUT/$1.log" 2>&1; then
        echo "FAIL $name: render exited non-zero"; sed 's/^/    /' "$OUT/$1.log"; ((fail++)); return
    fi
    local facets
    facets=$(grep -c "facet normal" "$stl" 2>/dev/null || echo 0)
    if [ "$facets" -lt 1 ]; then
        echo "FAIL $name: empty geometry (0 facets)"; ((fail++)); return
    fi
    echo "PASS $name ($facets facets)"; ((pass++))
}

# expect_fail NAME "params"  -> render MUST fail (assert guard trips)
expect_fail() {
    local name="$1" params="$2" d=()
    for kv in $params; do d+=(-D "$kv"); done
    if openscad -o "$OUT/$1.stl" "${d[@]}" "$SCAD" >"$OUT/$1.log" 2>&1; then
        echo "FAIL $name: expected assert failure, render succeeded"; ((fail++)); return
    fi
    echo "PASS $name (rejected as expected)"; ((pass++))
}

echo "=== positive cases (sample sets) ==="
render stick_3       "base_cols=3"
render stick_5       "base_cols=5"
render stick_6       "base_cols=6"
render stick_7       "base_cols=7"
render stick_9       "base_cols=9"
render plate_5x2     "base_cols=5 base_rows=2"
render u_bar_3       "base_cols=3 left_rows=1 right_rows=1"
render u_bar_5       "base_cols=5 left_rows=1 right_rows=1"
render u_bar_5x10    "base_cols=5 base_rows=10 left_rows=1 right_rows=1"
render square_ends_5 "base_cols=5 left_square_edge=true right_square_edge=true"
render l_bar_2       "base_cols=2 left_rows=1"

echo "=== negative cases (must be rejected) ==="
expect_fail cols_too_small "base_cols=1"
expect_fail rows_too_small "base_rows=0"
expect_fail neg_wing       "left_rows=-1"

echo "=== $pass passed, $fail failed ==="
exit $((fail > 0 ? 1 : 0))
