#!/usr/bin/env bash
# Picks the issue an agent stage should work on (the triggering issue, or the highest-priority
# oldest one in the queue), labels it in-progress, and writes its number to $GITHUB_OUTPUT.
# Prints nothing to the output when there is no work, so the caller skips the agent.
set -euo pipefail

: "${QUEUE_LABEL:?QUEUE_LABEL is required}"
readonly UNAVAILABLE_LABELS='["in-progress","needs-human","blocked"]'
readonly PRIORITIES=(P0 P1 P2 P3 "")

wip_limit_reached() {
  [[ -n "${WIP_LIMIT:-}" ]] || return 1
  local open_prs
  open_prs=$(gh pr list --state open --json number --jq 'length')
  (( open_prs >= WIP_LIMIT ))
}

is_available() {
  gh issue view "$1" --json labels,state --jq \
    "(.state == \"OPEN\") and ([.labels[].name] | any(IN($UNAVAILABLE_LABELS[])) | not)"
}

next_in_queue() {
  local priority args
  for priority in "${PRIORITIES[@]}"; do
    args=(--label "$QUEUE_LABEL")
    [[ -n "$priority" ]] && args+=(--label "$priority")
    gh issue list --state open "${args[@]}" \
      --search "-label:in-progress -label:needs-human -label:blocked" \
      --json number --jq 'sort_by(.number) | .[0].number // empty' | grep . && return
  done
}

main() {
  if wip_limit_reached; then
    echo "WIP limit of $WIP_LIMIT open PRs reached; leaving the queue alone."
    return
  fi

  local issue="${EVENT_ISSUE:-}"
  if [[ -n "$issue" && "$(is_available "$issue")" != "true" ]]; then
    echo "Issue #$issue is not available."
    return
  fi
  [[ -n "$issue" ]] || issue=$(next_in_queue || true)

  if [[ -z "$issue" ]]; then
    echo "Queue '$QUEUE_LABEL' is empty."
    return
  fi

  gh issue edit "$issue" --add-label in-progress
  echo "number=$issue" >> "$GITHUB_OUTPUT"
  echo "Claimed issue #$issue from '$QUEUE_LABEL'."
}

main
