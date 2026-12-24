#!/bin/bash

# Status line command for Claude Code
# Shows: remote control - model - git branch - session usage - weekly usage - context usage

input=$(cat)
cwd=$(echo "$input" | jq -r '.cwd')
session_id=$(echo "$input" | jq -r '.session_id // empty')
model=$(echo "$input" | jq -r '.model.display_name // empty')
# Drop any trailing parenthetical qualifier, e.g. "Opus 5 (1M context)" -> "Opus 5"
model="${model%% (*}"
five_hour=$(echo "$input" | jq -r '.rate_limits.five_hour.used_percentage // empty')
five_hour_resets_raw=$(echo "$input" | jq -r '.rate_limits.five_hour.resets_at // empty')
# Normalize resets_at into epoch seconds, whatever format it arrives in
# (epoch seconds, epoch milliseconds, or an ISO-8601/RFC-3339 string).
# Anything that can't be parsed is left empty and silently skipped.
five_hour_resets=""
if [ -n "$five_hour_resets_raw" ]; then
  if [[ "$five_hour_resets_raw" =~ ^[0-9]+(\.[0-9]+)?$ ]]; then
    epoch_int="${five_hour_resets_raw%%.*}"
    if [ "$epoch_int" -ge 100000000000 ] 2>/dev/null; then
      # 12+ digit values are epoch milliseconds, not seconds
      five_hour_resets=$(( epoch_int / 1000 ))
    else
      five_hour_resets="$epoch_int"
    fi
  else
    # Keep the zone so a UTC timestamp isn't misread as local time:
    # Z becomes +0000, and a +HH:MM offset loses its colon, to match date's %z.
    iso_norm=$(printf '%s' "$five_hour_resets_raw" \
      | sed -E 's/\.[0-9]+//; s/Z$/+0000/; s/([+-][0-9]{2}):([0-9]{2})$/\1\2/')
    if [[ "$iso_norm" =~ [+-][0-9]{4}$ ]]; then
      parsed=$(date -j -f "%Y-%m-%dT%H:%M:%S%z" "$iso_norm" +%s 2>/dev/null)
    else
      parsed=$(date -j -f "%Y-%m-%dT%H:%M:%S" "$iso_norm" +%s 2>/dev/null)
    fi
    if [ -z "$parsed" ]; then
      parsed=$(date -d "$five_hour_resets_raw" +%s 2>/dev/null)
    fi
    [ -n "$parsed" ] && five_hour_resets="$parsed"
  fi
fi
seven_day=$(echo "$input" | jq -r '.rate_limits.seven_day.used_percentage // empty')
effort=$(echo "$input" | jq -r '.effort.level // empty')
context=$(echo "$input" | jq -r '.context_window.used_percentage // empty')

# Colors (using tput for portability)
if tput setaf 1 &>/dev/null; then
  MAGENTA=$(tput setaf 9)
  ORANGE=$(tput setaf 172)
  PURPLE=$(tput setaf 141)
  CYAN=$(tput setaf 45)
  WHITE=$(tput setaf 7)
  GREEN=$(tput setaf 2)
  RESET=$(tput sgr0)
else
  MAGENTA="\033[2;31m"
  ORANGE="\033[2;33m"
  PURPLE="\033[2;35m"
  CYAN="\033[2;36m"
  WHITE="\033[2;37m"
  GREEN="\033[2;32m"
  RESET="\033[0m"
fi

# Remote control marker, shown only while remote control is on.
# The marker is a link (OSC 8) to the session on claude.ai.
# The input JSON has no field for this state. Claude Code keeps one state file
# for each process, and the file has a bridgeSessionId while remote control is on.
# The format of this file is not documented, so each failure shows no marker.
remote_info=""
if [ -n "$session_id" ]; then
  while IFS= read -r state_file; do
    read -r pid bridge_id < <(jq -r --arg id "$session_id" \
      'select(.sessionId == $id and (.bridgeSessionId // "") != "") | "\(.pid) \(.bridgeSessionId)"' \
      "$state_file" 2>/dev/null)
    # A process that crashed can leave its state file behind
    if [ -n "$pid" ] && kill -0 "$pid" 2>/dev/null; then
      remote_info="${GREEN}"$'\e]8;;'"https://claude.ai/code/${bridge_id}"$'\a'"/rc"$'\e]8;;\a'"${RESET}"
      break
    fi
  done < <(grep -lF "$session_id" "${CLAUDE_CONFIG_DIR:-$HOME/.claude}"/sessions/*.json 2>/dev/null)
fi

# Model, with the reasoning effort level appended when the model exposes one
model_info=""
if [ -n "$model" ]; then
  if [ -n "$effort" ]; then
    model_info="${MAGENTA}${model} ${effort}${RESET}"
  else
    model_info="${MAGENTA}${model}${RESET}"
  fi
fi

# Git branch (with dirty marker), skipping optional locks
git_branch=""
if branch=$(GIT_OPTIONAL_LOCKS=0 git -C "$cwd" branch --no-color 2>/dev/null | sed -e '/^[^*]/d' -e 's/* \(.*\)/\1/'); then
  if [ -n "$branch" ]; then
    dirty=$(GIT_OPTIONAL_LOCKS=0 git -C "$cwd" diff --quiet --ignore-submodules HEAD 2>/dev/null || echo '*')
    git_branch="${PURPLE}${branch}${dirty}${RESET}"
  fi
fi

# Claude.ai subscription usage
# Time remaining until the 5-hour session limit resets
session_remaining=""
if [ -n "$five_hour_resets" ]; then
  now=$(date +%s)
  remaining_secs=$(( five_hour_resets - now ))
  [ "$remaining_secs" -lt 0 ] && remaining_secs=0
  rem_h=$(( remaining_secs / 3600 ))
  rem_m=$(( (remaining_secs % 3600) / 60 ))
  if [ "$rem_h" -gt 0 ]; then
    session_remaining="${rem_h}h${rem_m}m"
  else
    session_remaining="${rem_m}m"
  fi
fi

session_info=""
if [ -n "$five_hour" ]; then
  session_info="${ORANGE}Session $(printf '%.0f' "$five_hour")%"
  [ -n "$session_remaining" ] && session_info="${session_info} (${session_remaining} left)"
  session_info="${session_info}${RESET}"
fi

weekly_info=""
[ -n "$seven_day" ] && weekly_info="${WHITE}Weekly $(printf '%.0f' "$seven_day")%${RESET}"

# Context window fill
context_info=""
[ -n "$context" ] && context_info="${CYAN}Ctx $(printf '%.0f' "$context")%${RESET}"

# Join non-empty segments with " - "
output=""
for seg in "$remote_info" "$model_info" "$git_branch" "$session_info" "$weekly_info" "$context_info"; do
  [ -z "$seg" ] && continue
  if [ -z "$output" ]; then
    output="$seg"
  else
    output="${output} - ${seg}"
  fi
done

printf "%b\n" "$output"
