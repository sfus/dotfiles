#!/bin/bash
# Put the workspace herdr just focused at the top of the focus history that
# herdr-workspace-picker sorts by. Runs as the workspace.focused event hook.
# Never fails loudly: a broken history only degrades the picker's order.

main() {
  local id
  id=$(jq -r '.data.workspace_id // empty' <<<"${HERDR_PLUGIN_EVENT_JSON:-}" 2>/dev/null)
  if [ -z "$id" ]; then
    id=$("${HERDR_BIN_PATH:-herdr}" workspace list |
      jq -r '.result.workspaces[] | select(.focused == true) | .workspace_id' | head -n 1)
  fi
  [ -n "$id" ] || return 0

  # Keep in sync with the history path in script/herdr-workspace-picker.
  local session
  session=$(basename "$(dirname "${HERDR_SOCKET_PATH:-}")")
  case "$session" in '' | . | /) session=default ;; esac
  local dir="${XDG_STATE_HOME:-$HOME/.local/state}/herdr-workspace-history"
  local file="$dir/$session"

  mkdir -p "$dir" || return 0
  local tmp
  tmp=$(mktemp "$file.XXXXXX") || return 0
  {
    printf '%s\n' "$id"
    [ -f "$file" ] && grep -v -x -F -e "$id" "$file"
  } | head -n 100 >"$tmp" && mv -f "$tmp" "$file"
  rm -f "$tmp"
}

main >/dev/null 2>&1
exit 0
