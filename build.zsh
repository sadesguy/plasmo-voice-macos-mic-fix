#!/bin/zsh
set -euo pipefail

root=${0:A:h}
version=1.0.0
expected_pv_sha=bac13b41dab014ae24abcd4ac845754fb629406f0adfc553e908810e01efc508

rpm_mc="/Applications/RPM-RolePlay.app/Contents/Resources/bin/TAIGO.ECore/minecraft"
prism_root="$HOME/Library/Application Support/PrismLauncher"

first_file() {
  local candidate
  for candidate in "$@"; do
    [[ -f "$candidate" ]] && { print -r -- "$candidate"; return 0; }
  done
  return 1
}

pv_jar=${PLASMOVOICE_JAR:-$(first_file \
  "$rpm_mc/mods/plasmovoice-2.0.9.jar" \
  "$prism_root/instances/1.20.4-plasmo-2.1.8/minecraft/mods/disabled-duplicates/plasmovoice-2.0.9.jar" \
  "$prism_root/instances/1.20.4-plasmo-2.0.9/minecraft/mods/plasmovoice-2.0.9.jar" || true)}

if [[ -n "${MIXIN_JAR:-}" ]]; then
  mixin_jar=$MIXIN_JAR
else
  mixin_candidates=(
    "$rpm_mc"/libraries/net/fabricmc/sponge-mixin/*/sponge-mixin-*.jar(N)
    "$prism_root"/libraries/net/fabricmc/sponge-mixin/*/sponge-mixin-*.jar(N)
  )
  mixin_jar=${mixin_candidates[1]:-}
fi

if [[ -n "${FABRIC_LOADER_JAR:-}" ]]; then
  loader_jar=$FABRIC_LOADER_JAR
else
  loader_candidates=(
    "$rpm_mc"/libraries/net/fabricmc/fabric-loader/*/fabric-loader-*.jar(N)
    "$prism_root"/libraries/net/fabricmc/fabric-loader/*/fabric-loader-*.jar(N)
  )
  loader_jar=${loader_candidates[1]:-}
fi

if [[ -n "${ASM_TREE_JAR:-}" ]]; then
  asm_tree_jar=$ASM_TREE_JAR
else
  asm_tree_candidates=(
    "$rpm_mc"/libraries/org/ow2/asm/asm-tree/*/asm-tree-*.jar(N)
    "$prism_root"/libraries/org/ow2/asm/asm-tree/*/asm-tree-*.jar(N)
  )
  asm_tree_jar=${asm_tree_candidates[1]:-}
fi

if [[ -n "${JAVAC:-}" ]]; then
  javac=$JAVAC
elif [[ -x "$prism_root/java/java-runtime-gamma/bin/javac" ]]; then
  javac="$prism_root/java/java-runtime-gamma/bin/javac"
else
  javac=$(command -v javac || true)
fi

if [[ -n "${JAR_TOOL:-}" ]]; then
  jar_tool=$JAR_TOOL
elif [[ -x "$prism_root/java/java-runtime-gamma/bin/jar" ]]; then
  jar_tool="$prism_root/java/java-runtime-gamma/bin/jar"
else
  jar_tool=$(command -v jar || true)
fi

for input in "$pv_jar" "$mixin_jar" "$loader_jar" "$asm_tree_jar" "$javac" "$jar_tool"; do
  if [[ -z "$input" || ! -e "$input" ]]; then
    print -u2 "missing build input: ${input:-not found}"
    print -u2 "set PLASMOVOICE_JAR, MIXIN_JAR, FABRIC_LOADER_JAR, ASM_TREE_JAR, JAVAC, or JAR_TOOL"
    exit 1
  fi
done

pv_sha=$(shasum -a 256 "$pv_jar" | awk '{print $1}')
if [[ "$pv_sha" != "$expected_pv_sha" && "${ALLOW_UNVERIFIED_PV:-0}" != 1 ]]; then
  print -u2 "refusing unexpected Plasmo Voice jar"
  print -u2 "expected: $expected_pv_sha"
  print -u2 "actual:   $pv_sha"
  print -u2 "use ALLOW_UNVERIFIED_PV=1 only after auditing compatibility"
  exit 1
fi

build_dir="$root/build"
classes_dir="$build_dir/classes"
stage_dir="$build_dir/stage"
dist_dir="$root/dist"

rm -rf "$build_dir"
mkdir -p "$classes_dir" "$stage_dir" "$dist_dir"

sources=("$root"/src/main/java/**/*.java(N))
if (( ${#sources} == 0 )); then
  print -u2 "no Java sources found"
  exit 1
fi

"$javac" \
  --release 17 \
  -proc:none \
  -encoding UTF-8 \
  -classpath "$pv_jar:$mixin_jar:$loader_jar:$asm_tree_jar" \
  -d "$classes_dir" \
  $sources

cp -R "$classes_dir"/. "$stage_dir"/
cp -R "$root/src/main/resources"/. "$stage_dir"/
mkdir -p "$stage_dir/META-INF"
cp "$root/LICENSE" "$stage_dir/META-INF/LICENSE"

artifact="$dist_dir/plasmo-macos-mic-fix-$version.jar"
sources_artifact="$dist_dir/plasmo-macos-mic-fix-$version-sources.jar"
rm -f "$artifact" "$sources_artifact"

(
  cd "$stage_dir"
  "$jar_tool" --create --file "$artifact" --manifest "$root/MANIFEST.MF" .
)

(
  cd "$root"
  "$jar_tool" --create --file "$sources_artifact" \
    src rpm-macos README.md README.ru.md CHANGELOG.md LICENSE build.zsh MANIFEST.MF
)

artifact_sha=$(shasum -a 256 "$artifact" | awk '{print $1}')
sources_sha=$(shasum -a 256 "$sources_artifact" | awk '{print $1}')

cat > "$dist_dir/BUILD-MANIFEST.txt" <<EOF
artifact=plasmo-macos-mic-fix-$version.jar
artifact.sha256=$artifact_sha
sources=plasmo-macos-mic-fix-$version-sources.jar
sources.sha256=$sources_sha
target.minecraft=1.20.4
target.fabric_loader=>=0.15.0
target.plasmovoice=2.0.9
target.plasmovoice.sha256=$pv_sha
compiler=$($javac -version 2>&1)
upstream.close_fix=https://github.com/plasmoapp/plasmo-voice/commit/626101f31f9530bb9f63eb80eb9bc2d1f2a949ce
upstream.replace_order_fix=https://github.com/plasmoapp/plasmo-voice/commit/56fbe69a565764fd58292a8874c9b64347dddc7b
EOF

print "$artifact"
print "sha256 $artifact_sha"
