#!/bin/sh
# sh tests/run.sh [script]      needs luau on PATH
D=$(dirname "$0"); S=${1:-$D/../scripts/angus_speedo.luau}; T=$(mktemp)
{ [ -z "$1" ] && echo 'local NEW = true' || echo 'local NEW = false'; echo 'local function SPEEDO(vise, require)'; grep -v '^--!' "$S"; echo; echo 'end'; cat "$D/drive.luau"; } > "$T"; luau "$T"; rm -f "$T"
