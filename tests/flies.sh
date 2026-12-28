#!/bin/sh
# sh tests/flies.sh [script]      needs luau on PATH. What each kind of vehicle is asked: an aircraft nothing, only a gearbox for its gears.
D=$(dirname "$0"); S=${1:-$D/../scripts/angus_speedo.luau}; T=$(mktemp)
{ echo 'local function SPEEDO(vise, require)'; grep -v '^--!' "$S"; echo; echo 'end'; cat "$D/flies.luau"; } > "$T"; luau "$T"; R=$?; rm -f "$T"; exit $R
