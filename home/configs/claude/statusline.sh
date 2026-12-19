#!/bin/sh
# Variables below are assigned by the eval of jq output.
# shellcheck disable=SC2154
eval "$(jq -r '@sh "
  model=\(.model.display_name)
  used=\(.context_window.used_percentage // "")
  rate=\(.rate_limits.five_hour.used_percentage // "")
  reset_at=\(.rate_limits.five_hour.resets_at // "")
  week=\(.rate_limits.seven_day.used_percentage // "")
  week_reset_at=\(.rate_limits.seven_day.resets_at // "")
  effort=\(.effort.level // "")
  added=\(.cost.total_lines_added // 0)
  removed=\(.cost.total_lines_removed // 0)
  cache_exp=\(.prompt_cache.expires_at // "")
"')"

dim() {
    printf '\033[2m%s\033[0m' "$1"
}

sep=$(dim " │ ")

color_pct() {
    n=$(printf "%.0f" "$1")
    if [ "$n" -ge 80 ]; then c=31; elif [ "$n" -ge 50 ]; then c=33; else c=32; fi
    printf '\033[1;%sm%s%%\033[0m' "$c" "$n"
}

time_left() {
    now=$(date -u +%s)
    [ "$1" -gt "$now" ] 2>/dev/null || return
    diff=$(($1 - now))
    days=$((diff / 86400))
    hours=$(((diff % 86400) / 3600))
    mins=$(((diff % 3600) / 60))
    if [ "$days" -gt 0 ]; then
        left=$(printf "%dd%02dh" "$days" "$hours")
    elif [ "$hours" -gt 0 ]; then
        left=$(printf "%dh%02dm" "$hours" "$mins")
    else
        left=$(printf "%dm" "$mins")
    fi
    printf ' %s' "$(dim "󰅐 $left")"
}

printf '\033[1;34m󰚩 %s\033[0m' "$model"

if [ -n "$effort" ]; then
    case "$effort" in
    low) c=32 ;;
    medium) c=36 ;;
    high) c=33 ;;
    xhigh) c=35 ;;
    *) c=31 ;;
    esac
    printf '%s%s \033[1;%sm%s\033[0m' "$sep" "$(dim "")" "$c" "$effort"
fi

[ -n "$used" ] && printf '%s%s %s' "$sep" "$(dim "󰍛")" "$(color_pct "$used")"
if [ -n "$cache_exp" ]; then
    cache_left=$((cache_exp - $(date -u +%s)))
    if [ "$cache_left" -le 0 ]; then
        printf '%s%s \033[31mcold\033[0m' "$sep" "$(dim "󰆼")"
    elif [ "$cache_left" -lt 600 ]; then
        printf '%s%s \033[33m%dm\033[0m' "$sep" "$(dim "󰆼")" $((cache_left / 60))
    else
        printf '%s%s' "$sep" "$(dim "󰆼 $((cache_left / 60))m")"
    fi
fi
[ -n "$rate" ] && printf '%s%s %s%s' "$sep" "$(dim "󰊚")" "$(color_pct "$rate")" "$(time_left "$reset_at")"
if [ -n "$week" ]; then
    printf '%s%s %s%s' "$sep" "$(dim "󰃭")" "$(color_pct "$week")" "$(time_left "$week_reset_at")"
fi
if [ "$added" -gt 0 ] || [ "$removed" -gt 0 ]; then
    printf '%s\033[32m+%s\033[0m \033[31m-%s\033[0m' "$sep" "$added" "$removed"
fi
