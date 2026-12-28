#!/bin/bash
# Status line: model | context % | 5-hour limit % (+reset) | weekly limit %
in=$(cat)
model=$(echo "$in" | jq -r '.model.display_name // "Claude"')
ctx=$(echo "$in" | jq -r '.context_window.used_percentage // empty')
f=$(echo "$in" | jq -r '.rate_limits.five_hour.used_percentage // empty')
fr=$(echo "$in" | jq -r '.rate_limits.five_hour.resets_at // empty')
w=$(echo "$in" | jq -r '.rate_limits.seven_day.used_percentage // empty')
# share real rate-limit numbers with the WezTerm bar
[ -n "$f" ] && echo "$in" | jq -c '.rate_limits' > ~/.cache/claude-ratelimits.json.tmp && mv ~/.cache/claude-ratelimits.json.tmp ~/.cache/claude-ratelimits.json
out="🤖 $model"
[ -n "$ctx" ] && out="$out | ctx $(printf '%.0f' "$ctx")%"
if [ -n "$f" ]; then
  out="$out | 5h: $(printf '%.0f' "$f")%"
  if [ -n "$fr" ]; then
    left=$(( fr - $(date +%s) )); [ $left -lt 0 ] && left=0
    out="$out (resets in $((left/3600))h$(( (left%3600)/60 ))m)"
  fi
else
  out="$out | 5h: n/a yet"
fi
[ -n "$w" ] && out="$out | week: $(printf '%.0f' "$w")%"
echo "$out"
