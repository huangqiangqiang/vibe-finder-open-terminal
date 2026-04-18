#!/bin/bash

set -u

APP_NAME="Finder Terminal.app"
APP_BUNDLE_ID="com.example.finderterminal"
EXT_BUNDLE_ID="${APP_BUNDLE_ID}.extension"
EXT_PRODUCT="FinderTerminalExtension.appex"
DEFAULT_APP_PATH="/Applications/${APP_NAME}"
REQUESTED_APP_PATH="${1:-$DEFAULT_APP_PATH}"
APP_PATH=""
EXT_PATH=""

SOFT_WARNINGS=0
HARD_FAILURES=0

log() {
  printf '[finder-terminal-uninstall] %s\n' "$*"
}

warn() {
  printf '[finder-terminal-uninstall] warning: %s\n' "$*" >&2
  SOFT_WARNINGS=1
}

fail() {
  printf '[finder-terminal-uninstall] error: %s\n' "$*" >&2
  HARD_FAILURES=1
}

run_quiet() {
  "$@" >/dev/null 2>&1
}

registered_app_path() {
  local output
  output="$(pluginkit -m -A -D -vv -i "$EXT_BUNDLE_ID" 2>/dev/null || true)"
  printf '%s\n' "$output" | sed -n 's/^[[:space:]]*Parent Bundle = //p' | head -n 1
}

resolve_app_path() {
  local candidate

  for candidate in \
    "$REQUESTED_APP_PATH" \
    "$DEFAULT_APP_PATH" \
    "$HOME/Applications/${APP_NAME}" \
    "$(registered_app_path)"; do
    if [ -n "$candidate" ] && { [ -e "$candidate" ] || [ -L "$candidate" ]; }; then
      APP_PATH="$candidate"
      EXT_PATH="${APP_PATH}/Contents/PlugIns/${EXT_PRODUCT}"
      return 0
    fi
  done

  APP_PATH="$REQUESTED_APP_PATH"
  EXT_PATH="${APP_PATH}/Contents/PlugIns/${EXT_PRODUCT}"
  return 0
}

kill_if_running() {
  local pattern="$1"
  if pgrep -f "$pattern" >/dev/null 2>&1; then
    log "Stopping process: ${pattern}"
    if ! pkill -f "$pattern" >/dev/null 2>&1; then
      warn "Could not stop process: ${pattern}"
    fi
  fi
}

remove_optional_path() {
  local path="$1"
  if [ ! -e "$path" ] && [ ! -L "$path" ]; then
    return 0
  fi

  if rm -rf "$path" >/dev/null 2>&1; then
    log "Removed ${path}"
    return 0
  fi

  warn "Could not remove ${path}"
  return 0
}

remove_app_bundle() {
  local path="$1"
  if [ ! -e "$path" ] && [ ! -L "$path" ]; then
    log "App bundle not found at ${path}"
    return 0
  fi

  if rm -rf "$path" >/dev/null 2>&1; then
    log "Removed ${path}"
    return 0
  fi

  fail "Could not remove ${path}"
  return 1
}

verify_extension_removed() {
  local output
  output="$(pluginkit -m -A -D -vv -i "$EXT_BUNDLE_ID" 2>/dev/null || true)"
  if printf '%s' "$output" | grep -q "$EXT_BUNDLE_ID"; then
    fail "Finder extension is still registered"
    return 1
  fi
  log "Finder extension registration removed"
  return 0
}

resolve_app_path

log "Uninstalling Finder Terminal from ${APP_PATH}"

kill_if_running "${APP_PATH}/Contents/MacOS/FinderTerminalHost"
kill_if_running "${APP_PATH}/Contents/PlugIns/FinderTerminalExtension.appex/Contents/MacOS/FinderTerminalExtension"

if [ -e "$EXT_PATH" ] || [ -L "$EXT_PATH" ]; then
  log "Unregistering Finder extension"
  if ! run_quiet pluginkit -r "$EXT_PATH"; then
    warn "pluginkit could not unregister ${EXT_PATH}"
  fi
fi

registered_path="$(registered_app_path)"
if [ -n "$registered_path" ] && [ "$registered_path" != "$APP_PATH" ]; then
  registered_ext_path="${registered_path}/Contents/PlugIns/${EXT_PRODUCT}"
  if [ -e "$registered_ext_path" ] || [ -L "$registered_ext_path" ]; then
    log "Unregistering Finder extension from ${registered_ext_path}"
    if ! run_quiet pluginkit -r "$registered_ext_path"; then
      warn "pluginkit could not unregister ${registered_ext_path}"
    fi
  fi
fi

if command -v pluginkit >/dev/null 2>&1; then
  run_quiet pluginkit -e ignore -i "$EXT_BUNDLE_ID" || true
fi

remove_app_bundle "$APP_PATH"

if [ -n "${registered_path:-}" ] && [ "$registered_path" != "$APP_PATH" ]; then
  remove_app_bundle "$registered_path"
fi

remove_optional_path "$HOME/Library/Preferences/${APP_BUNDLE_ID}.plist"
remove_optional_path "$HOME/Library/Preferences/${EXT_BUNDLE_ID}.plist"
remove_optional_path "$HOME/Library/Caches/${APP_BUNDLE_ID}"
remove_optional_path "$HOME/Library/Caches/${EXT_BUNDLE_ID}"
remove_optional_path "$HOME/Library/Saved Application State/${APP_BUNDLE_ID}.savedState"
remove_optional_path "$HOME/Library/Containers/${APP_BUNDLE_ID}"
remove_optional_path "$HOME/Library/Containers/${EXT_BUNDLE_ID}"

log "Restarting Finder"
run_quiet killall Finder || true
sleep 1
run_quiet open -a Finder || true

verify_extension_removed

if [ "$HARD_FAILURES" -ne 0 ]; then
  exit 1
fi

if [ "$SOFT_WARNINGS" -ne 0 ]; then
  log "Uninstall completed with warnings"
  exit 0
fi

log "Uninstall completed"
exit 0
