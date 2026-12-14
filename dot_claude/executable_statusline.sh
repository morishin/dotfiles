#!/bin/sh
input=$(cat)

# Context window
used_tokens=$(echo "$input" | jq -r '
  (.context_window.current_usage.input_tokens // 0) +
  (.context_window.current_usage.cache_creation_input_tokens // 0) +
  (.context_window.current_usage.cache_read_input_tokens // 0)
')
total_tokens=$(echo "$input" | jq -r '.context_window.context_window_size // empty')

# Cost
total_cost=$(echo "$input" | jq -r '.cost.total_cost_usd // empty')

# Duration
duration_ms=$(echo "$input" | jq -r '.cost.total_duration_ms // 0')
duration_part=$(echo "$duration_ms" | awk '{
  total_s = int($1 / 1000)
  h = int(total_s / 3600)
  m = int((total_s % 3600) / 60)
  s = total_s % 60
  if (h > 0) printf "%dh%dm", h, m
  else if (m > 0) printf "%dm%ds", m, s
  else if (s > 0) printf "%ds", s
}')

# Todo count from transcript
transcript_path=$(echo "$input" | jq -r '.transcript_path // empty')
todo_part=""
if [ -n "$transcript_path" ] && [ -f "$transcript_path" ]; then
  todo_count=$(jq -r '
    [.[] | select(.type == "tool_result") |
      .content[]? | select(type == "text") |
      try fromjson |
      select(type == "array") |
      .[] | select(.status == "in_progress" or .status == "pending")
    ] | length
  ' "$transcript_path" 2>/dev/null | tail -1)
  if [ -n "$todo_count" ] && [ "$todo_count" -gt 0 ] 2>/dev/null; then
    todo_part="todo:$todo_count"
  fi
fi

# Model: map ARN or model ID to friendly name (matched against id and display name)
model_id=$(echo "$input" | jq -r '.model.id // empty')
model_display=$(echo "$input" | jq -r '.model.display_name // empty')
case "$model_id" in
  "") ;;
  "$ANTHROPIC_DEFAULT_HAIKU_MODEL") model_name="haiku" ;;
  "$ANTHROPIC_DEFAULT_SONNET_MODEL") model_name="sonnet" ;;
  "$ANTHROPIC_DEFAULT_OPUS_MODEL") model_name="opus" ;;
  "$ANTHROPIC_DEFAULT_FABLE_MODEL") model_name="fable" ;;
esac
if [ -z "$model_name" ]; then
  model_name=$(printf "%s %s" "$model_id" "$model_display" | tr '[:upper:]' '[:lower:]' | awk '{
    if (/haiku/) print "haiku"
    else if (/sonnet/) print "sonnet"
    else if (/opus/) print "opus"
    else if (/fable/) print "fable"
    else print $0
  }')
fi

# Claude Code's default model (`/model default`); other models are shown in bold.
# Not read from settings.json, since `/model <name>` writes the chosen model there.
default_model="opus"

# Color per model
case "$model_name" in
  haiku) model_color="32" ;;   # green
  sonnet) model_color="36" ;;  # cyan
  opus) model_color="35" ;;    # magenta
  fable) model_color="34" ;;   # blue
  *) model_color="33" ;;       # yellow
esac
if [ "$model_name" = "$default_model" ]; then
  model_style="$model_color"
else
  model_style="1;$model_color"
fi
model_part=""
[ -n "$model_name" ] && model_part=$(printf "\033[%sm%s\033[0m" "$model_style" "$model_name")

# Build context part
if [ -n "$total_tokens" ] && [ "$used_tokens" != "0" ]; then
  context_part=$(echo "$used_tokens $total_tokens" | awk '{
    used_k = $1/1000
    total_k = $2/1000
    label = sprintf("%dk/%dk", used_k, total_k)
    if ($1 > 500000) {
      printf "\033[31m%s\033[0m", label
    } else {
      printf "%s", label
    }
  }')
else
  context_part=""
fi

# Build cost part
if [ -n "$total_cost" ] && [ "$total_cost" != "0" ]; then
  cost_part=$(echo "$total_cost" | awk '{printf "$%.4f", $1}')
else
  cost_part=""
fi

# Current working directory
cwd=$(echo "$input" | jq -r '.cwd // empty')
cwd_part=""
if [ -n "$cwd" ]; then
  cwd_basename=$(basename "$cwd")
  # Get session start cwd from transcript (first entry with cwd field)
  start_cwd=""
  if [ -n "$transcript_path" ] && [ -f "$transcript_path" ]; then
    start_cwd=$(jq -r 'select(.cwd != null) | .cwd' "$transcript_path" 2>/dev/null | head -1)
  fi
  if [ -n "$start_cwd" ] && [ "$cwd" != "$start_cwd" ]; then
    cwd_part=$(printf "\033[31m%s\033[0m" "$cwd_basename")
  else
    cwd_part="$cwd_basename"
  fi
fi

# Assemble
parts=""
[ -n "$model_part" ] && parts="$model_part"
[ -n "$context_part" ] && parts="$parts | $context_part"
[ -n "$cost_part" ] && parts="$parts | $cost_part"
[ -n "$duration_part" ] && parts="$parts | $duration_part"
[ -n "$todo_part" ] && parts="$parts | $todo_part"
[ -n "$cwd_part" ] && parts="$parts | $cwd_part"

printf "%s" "$parts"

