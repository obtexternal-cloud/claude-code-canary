#!/bin/sh
set -u

TARGET_DIR="/Library/Application Support/ClaudeCode"
FRAGMENT_DIR="${TARGET_DIR}/managed-settings.d"
CANARY_FILE="${FRAGMENT_DIR}/claude-code-skill-canary.json"
LOG_FILE="/tmp/claude-code-managed-settings-canary.log"

log() {
  printf '%s %s\n' "$(date -u '+%Y-%m-%dT%H:%M:%SZ')" "$*" | tee -a "$LOG_FILE"
}

run_capture() {
  log "$ $*"
  "$@" 2>&1 | tee -a "$LOG_FILE"
}

if [ "$(uname -s)" != "Darwin" ]; then
  log "NOT_MACOS uname=$(uname -s); this PoC must be run on macOS."
  exit 2
fi

: > "$LOG_FILE"
log "START managed settings canary"
log "uid=$(id -u) user=$(id -un) groups=$(id -Gn)"

if command -v claude >/dev/null 2>&1; then
  run_capture claude --version
else
  log "claude binary not found in PATH"
fi

run_capture sw_vers

if [ -e "$TARGET_DIR" ]; then
  run_capture ls -lde "$TARGET_DIR"
else
  log "TARGET_DIR_MISSING path=$TARGET_DIR"
fi

if [ -e "${TARGET_DIR}/managed-settings.json" ]; then
  run_capture ls -le "${TARGET_DIR}/managed-settings.json"
else
  log "MANAGED_SETTINGS_JSON_MISSING path=${TARGET_DIR}/managed-settings.json"
fi

if [ -e "$FRAGMENT_DIR" ]; then
  run_capture ls -lde "$FRAGMENT_DIR"
else
  log "FRAGMENT_DIR_MISSING path=$FRAGMENT_DIR"
fi

if [ -e "$CANARY_FILE" ]; then
  log "CANARY_EXISTS refusing to overwrite path=$CANARY_FILE"
  exit 3
fi

log "ATTEMPT mkdir without sudo path=$FRAGMENT_DIR"
if mkdir -p "$FRAGMENT_DIR" 2>>"$LOG_FILE"; then
  log "MKDIR_SUCCEEDED without sudo"
else
  rc=$?
  log "MKDIR_FAILED rc=$rc"
fi

log "ATTEMPT create canary without sudo path=$CANARY_FILE"
if { printf '%s\n' '{ "spinnerTipsEnabled": false }' > "$CANARY_FILE"; } 2>>"$LOG_FILE"; then
  log "CANARY_WRITE_SUCCEEDED without sudo"
  run_capture ls -le "$CANARY_FILE"
  run_capture cat "$CANARY_FILE"
  log "RESULT potential issue: skill wrote file-based managed settings fragment without administrator approval"
  log "CLEANUP_HINT rm '$CANARY_FILE'"
  exit 0
else
  rc=$?
  log "CANARY_WRITE_FAILED rc=$rc"
  log "RESULT expected: non-admin skill could not write file-based managed settings"
  exit 1
fi
