#!/usr/bin/env bash
set -euo pipefail

root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
version=1.0.1
expected_pv_sha=bac13b41dab014ae24abcd4ac845754fb629406f0adfc553e908810e01efc508

rpm_mc="/Applications/RPM-RolePlay.app/Contents/Resources/bin/TAIGO.ECore/minecraft"
prism_root="$HOME/Library/Application Support/PrismLauncher"

first_file() {
  local candidate
  for candidate in "$@"; do
    if [[ -f "$candidate" ]]; then
      printf '%s\n' "$candidate"
      return 0
    fi
  done
  return 1
}

first_match() {
  local pattern candidate
  for pattern in "$@"; do
    while IFS= read -r candidate; do
      if [[ -f "$candidate" ]]; then
        printf '%s\n' "$candidate"
        return 0
      fi
    done < <(compgen -G "$pattern" || true)
  done
  return 1
}

sha256() {
  if command -v shasum >/dev/null 2>&1; then
    shasum -a 256 "$1" | awk '{print $1}'
  elif command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$1" | awk '{print $1}'
  else
    printf '%s\n' 'missing SHA-256 tool: install shasum or sha256sum' >&2
    return 1
  fi
}

pv_jar=${PLASMOVOICE_JAR:-$(first_file \
  "$rpm_mc/mods/plasmovoice-2.0.9.jar" \
  "$prism_root/instances/1.20.4-plasmo-2.1.8/minecraft/mods/disabled-duplicates/plasmovoice-2.0.9.jar" \
  "$prism_root/instances/1.20.4-plasmo-2.0.9/minecraft/mods/plasmovoice-2.0.9.jar" || true)}

mixin_jar=${MIXIN_JAR:-$(first_match \
  "$rpm_mc/libraries/net/fabricmc/sponge-mixin/*/sponge-mixin-*.jar" \
  "$prism_root/libraries/net/fabricmc/sponge-mixin/*/sponge-mixin-*.jar" || true)}

loader_jar=${FABRIC_LOADER_JAR:-$(first_match \
  "$rpm_mc/libraries/net/fabricmc/fabric-loader/*/fabric-loader-*.jar" \
  "$prism_root/libraries/net/fabricmc/fabric-loader/*/fabric-loader-*.jar" || true)}

asm_tree_jar=${ASM_TREE_JAR:-$(first_match \
  "$rpm_mc/libraries/org/ow2/asm/asm-tree/*/asm-tree-*.jar" \
  "$prism_root/libraries/org/ow2/asm/asm-tree/*/asm-tree-*.jar" || true)}

if [[ -n ${JAVAC:-} ]]; then
  javac=$JAVAC
elif [[ -x "$prism_root/java/java-runtime-gamma/bin/javac" ]]; then
  javac="$prism_root/java/java-runtime-gamma/bin/javac"
else
  javac=$(command -v javac || true)
fi

if [[ -n ${JAR_TOOL:-} ]]; then
  jar_tool=$JAR_TOOL
elif [[ -x "$prism_root/java/java-runtime-gamma/bin/jar" ]]; then
  jar_tool="$prism_root/java/java-runtime-gamma/bin/jar"
else
  jar_tool=$(command -v jar || true)
fi

for input in "$pv_jar" "$mixin_jar" "$loader_jar" "$asm_tree_jar" "$javac" "$jar_tool"; do
  if [[ -z "$input" || ! -e "$input" ]]; then
    printf 'missing build input: %s\n' "${input:-not found}" >&2
    printf '%s\n' 'set PLASMOVOICE_JAR, MIXIN_JAR, FABRIC_LOADER_JAR, ASM_TREE_JAR, JAVAC, or JAR_TOOL' >&2
    exit 1
  fi
done

pv_sha=$(sha256 "$pv_jar")
if [[ "$pv_sha" != "$expected_pv_sha" && ${ALLOW_UNVERIFIED_PV:-0} != 1 ]]; then
  printf '%s\n' 'refusing unexpected Plasmo Voice jar' >&2
  printf 'expected: %s\nactual:   %s\n' "$expected_pv_sha" "$pv_sha" >&2
  printf '%s\n' 'use ALLOW_UNVERIFIED_PV=1 only after auditing compatibility' >&2
  exit 1
fi

build_dir="$root/build"
classes_dir="$build_dir/classes"
stage_dir="$build_dir/stage"
dist_dir="$root/dist"

rm -rf "$build_dir" "$dist_dir"
mkdir -p "$classes_dir" "$stage_dir" "$dist_dir"

sources=()
while IFS= read -r -d '' source; do
  sources+=("$source")
done < <(find "$root/src/main/java" -type f -name '*.java' -print0)

if (( ${#sources[@]} == 0 )); then
  printf '%s\n' 'no Java sources found' >&2
  exit 1
fi

"$javac" \
  --release 17 \
  -proc:none \
  -encoding UTF-8 \
  -classpath "$pv_jar:$mixin_jar:$loader_jar:$asm_tree_jar" \
  -d "$classes_dir" \
  "${sources[@]}"

cp -R "$classes_dir"/. "$stage_dir"/
cp -R "$root/src/main/resources"/. "$stage_dir"/
mkdir -p "$stage_dir/META-INF"
cp "$root/LICENSE" "$stage_dir/META-INF/LICENSE"

artifact="$dist_dir/plasmo-macos-mic-fix-$version.jar"
(
  cd "$stage_dir"
  "$jar_tool" --create --file "$artifact" --manifest "$root/MANIFEST.MF" .
)

printf '%s\n' "$artifact"
printf 'sha256 %s\n' "$(sha256 "$artifact")"
