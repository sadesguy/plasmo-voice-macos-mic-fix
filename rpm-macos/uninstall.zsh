#!/bin/zsh
set -euo pipefail

app=${1:-${RPM_APP:-/Applications/RPM-RolePlay.app}}
fix_home="$HOME/.pv-macos-mic-fix"
agent="$HOME/Library/LaunchAgents/dev.sadesguy.plasmo-macos-mic-fix.plist"
label=dev.sadesguy.plasmo-macos-mic-fix
helper="$fix_home/ensure-rpm-mic-fix.zsh"
jar="$fix_home/plasmo-macos-mic-fix-1.0.0.jar"
base_options_file="$fix_home/java-tool-options.before-fix"

launchctl bootout "gui/$UID/$label" >/dev/null 2>&1 || true

if [[ -f "$base_options_file" ]]; then
  base_options=$(cat "$base_options_file")
  if [[ -n "$base_options" ]]; then
    launchctl setenv JAVA_TOOL_OPTIONS "$base_options"
  else
    launchctl unsetenv JAVA_TOOL_OPTIONS 2>/dev/null || true
  fi
fi

rm -f "$agent" "$jar" "$helper" "$fix_home/helper.log" "$base_options_file"
rmdir "$fix_home" >/dev/null 2>&1 || true

print "Uninstalled. Quit and restart RPM RolePlay."
