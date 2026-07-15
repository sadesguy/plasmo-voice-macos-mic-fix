#!/bin/zsh
set -euo pipefail

app=${RPM_APP:-/Applications/RPM-RolePlay.app}
minecraft="$app/Contents/Resources/bin/TAIGO.ECore/minecraft"
fix_home=${PV_MAC_MIC_FIX_HOME:-"$HOME/.pv-macos-mic-fix"}
fix_jar="$fix_home/plasmo-macos-mic-fix-1.0.0.jar"
base_options_file="$fix_home/java-tool-options.before-fix"
log_file="$fix_home/helper.log"
plasmo_jar="$minecraft/mods/plasmovoice-2.0.9.jar"
property="-Dfabric.addMods=$fix_jar"

mkdir -p "$fix_home"
[[ -f "$base_options_file" ]] || : > "$base_options_file"

base_options=$(cat "$base_options_file")
if [[ -f "$plasmo_jar" && -f "$fix_jar" ]]; then
  desired_options="${base_options:+$base_options }$property"
  enabled=true
else
  desired_options=$base_options
  enabled=false
fi

current_options=$(launchctl getenv JAVA_TOOL_OPTIONS 2>/dev/null || true)
if [[ "$current_options" != "$desired_options" ]]; then
  if [[ -n "$desired_options" ]]; then
    launchctl setenv JAVA_TOOL_OPTIONS "$desired_options"
  else
    launchctl unsetenv JAVA_TOOL_OPTIONS 2>/dev/null || true
  fi
  print "$(date '+%Y-%m-%d %H:%M:%S') enabled=$enabled updated JAVA_TOOL_OPTIONS" >> "$log_file"
fi
