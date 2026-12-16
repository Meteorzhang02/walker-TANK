#!/usr/bin/env bash
# Runs any command with user:// moved to <parent of repo>/scratch-appdata.
# On Windows user:// is under %APPDATA%; HOME does nothing (CHANGE-BRIEF section 3).
#   bash scripts/with-scratch.sh bash scripts/run-test.sh test_save_store.gd 60
scratch="$(cd "$(dirname "$0")/../.." && pwd -W)/scratch-appdata"
mkdir -p "$scratch"
APPDATA="$scratch" exec "$@"
