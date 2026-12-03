#!/bin/sh
# WhatIF: shows the person's prompt (PreInvocation) and the agent's final
# reply (Stop) in the WhatIF conversation this agy conversation is attached
# to. agy waits for its hooks, so the work runs detached and the hook returns
# at once. Prints nothing and always exits 0. Needs sh, perl and curl.
payload=$(cat) || exit 0
root=${PLUGIN_ROOT:-.}
data=${PLUGIN_DATA:-}
[ -n "$data" ] || exit 0
(
  umask 077
  printf '%s' "$payload" | perl "$root/scripts/mirror.pl" "$data"
) </dev/null >/dev/null 2>&1 &
exit 0
