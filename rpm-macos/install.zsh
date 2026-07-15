#!/bin/zsh
set -euo pipefail

root=${0:A:h:h}
app=${1:-${RPM_APP:-/Applications/RPM-RolePlay.app}}
minecraft="$app/Contents/Resources/bin/TAIGO.ECore/minecraft"
fix_home="$HOME/.pv-macos-mic-fix"
agent="$HOME/Library/LaunchAgents/dev.sadesguy.plasmo-macos-mic-fix.plist"
label=dev.sadesguy.plasmo-macos-mic-fix
artifact="$root/dist/plasmo-macos-mic-fix-1.0.0.jar"
helper_source="$root/rpm-macos/ensure-rpm-mic-fix.zsh"
helper="$fix_home/ensure-rpm-mic-fix.zsh"

[[ -d "$minecraft" ]] || { print -u2 "RPM Minecraft directory not found: $minecraft"; exit 1; }
[[ -f "$minecraft/mods/plasmovoice-2.0.9.jar" ]] || { print -u2 "Plasmo Voice 2.0.9 not found in RPM"; exit 1; }
[[ -f "$artifact" ]] || { print -u2 "compiled JAR missing: $artifact"; exit 1; }

mkdir -p "$fix_home" "$HOME/Library/LaunchAgents"

base_options_file="$fix_home/java-tool-options.before-fix"
if [[ ! -f "$base_options_file" ]]; then
  launchctl getenv JAVA_TOOL_OPTIONS > "$base_options_file" 2>/dev/null || : > "$base_options_file"
fi

cp "$artifact" "$fix_home/"
cp "$helper_source" "$helper"
chmod 755 "$helper"

cat > "$agent" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key>
  <string>$label</string>
  <key>ProgramArguments</key>
  <array>
    <string>/bin/zsh</string>
    <string>$helper</string>
  </array>
  <key>RunAtLoad</key>
  <true/>
  <key>StartInterval</key>
  <integer>30</integer>
  <key>ProcessType</key>
  <string>Background</string>
</dict>
</plist>
EOF
chmod 644 "$agent"

launchctl bootout "gui/$UID/$label" >/dev/null 2>&1 || true
launchctl bootstrap "gui/$UID" "$agent"
launchctl kickstart -k "gui/$UID/$label"

RPM_APP="$app" "$helper"

expected_sha=$(awk -F= '/^artifact.sha256=/{print $2}' "$root/dist/BUILD-MANIFEST.txt")
actual_sha=$(shasum -a 256 "$fix_home/${artifact:t}" | awk '{print $1}')
[[ -z "$expected_sha" || "$actual_sha" == "$expected_sha" ]] || {
  print -u2 "installed JAR checksum mismatch"
  exit 1
}

print "Installed: $fix_home/${artifact:t}"
print "LaunchAgent: $agent"
print "Quit both Minecraft and RPM RolePlay, then reopen RPM RolePlay."
