# Plasmo Voice 2.0.9 macOS Mic Fix

English | [Русский](README.ru.md)

Unofficial client-only Fabric Mixin hotfix for Minecraft `1.20.4` and Plasmo
Voice `2.0.9` on macOS.

The mod:

1. fixes the inverted `JavaxInputDevice.close()` condition;
2. closes the current Java Sound/CoreAudio input before opening a replacement.

These are narrow backports of upstream fixes:

- [`626101f3`](https://github.com/plasmoapp/plasmo-voice/commit/626101f31f9530bb9f63eb80eb9bc2d1f2a949ce)
- [`56fbe69a`](https://github.com/plasmoapp/plasmo-voice/commit/56fbe69a565764fd58292a8874c9b64347dddc7b)

Related upstream report: [plasmo-voice#524](https://github.com/plasmoapp/plasmo-voice/issues/524).

## Compatibility

- macOS
- Minecraft **exactly** `1.20.4`
- Fabric Loader `0.15.0` or newer
- Plasmo Voice **exactly** `2.0.9`
- Java 17 or newer

The mod does not replace or bundle Plasmo Voice. Fabric Loader rejects unsupported
Minecraft or Plasmo Voice versions.

## Installation

1. Download `plasmo-macos-mic-fix-1.0.1.jar` from the latest release, or build it.
2. Put the JAR in the Fabric instance's `mods` directory next to
   `plasmovoice-2.0.9.jar`.
3. Start the instance normally.

For Prism Launcher, open the instance, choose **Edit → Mods → Add file**, and
select the JAR from `dist/`.

## Build

Requirements:

- Bash
- Java 17 JDK (`javac` and `jar`)
- Plasmo Voice `2.0.9` JAR
- Fabric Sponge Mixin JAR
- Fabric Loader and ASM Tree JARs

On a Mac with RPM RolePlay or Prism Launcher installed, dependency discovery is
automatic:

```bash
./build.sh
```

Otherwise provide paths:

```bash
PLASMOVOICE_JAR=/path/to/plasmovoice-2.0.9.jar \
MIXIN_JAR=/path/to/sponge-mixin.jar \
FABRIC_LOADER_JAR=/path/to/fabric-loader.jar \
ASM_TREE_JAR=/path/to/asm-tree.jar \
JAVAC=/path/to/jdk-17/bin/javac \
JAR_TOOL=/path/to/jdk-17/bin/jar \
./build.sh
```

The script cleans `build/` and `dist/`, then produces one file:

```text
dist/plasmo-macos-mic-fix-1.0.1.jar
```

## Safety and scope

- Client only; server unchanged.
- No microphone recording, networking, telemetry, watchdog, or bundled Plasmo
  Voice classes.
- Mixins activate only with Plasmo Voice `2.0.9`.
- Back up the instance before testing unofficial mods.

## License

MIT. Plasmo Voice remains licensed and distributed by its own authors.
