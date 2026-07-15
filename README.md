# Plasmo Voice 2.0.9 macOS Mic Fix

English | [Русский](README.ru.md)

Unofficial client-only Fabric Mixin hotfix for Minecraft `1.20.4` and the
Plasmo Voice `2.0.9` embedded in RPM RolePlay.

It leaves RPM's managed mod files unchanged. The hotfix:

1. fixes the inverted `JavaxInputDevice.close()` condition;
2. closes the current Java Sound/CoreAudio input before opening a replacement.

These are narrow backports of upstream fixes:

- [`626101f3`](https://github.com/plasmoapp/plasmo-voice/commit/626101f31f9530bb9f63eb80eb9bc2d1f2a949ce)
- [`56fbe69a`](https://github.com/plasmoapp/plasmo-voice/commit/56fbe69a565764fd58292a8874c9b64347dddc7b)

Related report: [plasmo-voice#524](https://github.com/plasmoapp/plasmo-voice/issues/524).

## Compatibility

- macOS
- Minecraft `1.20.4`
- Fabric Loader `0.15.0` or newer
- Plasmo Voice **exactly** `2.0.9`
- Java 17 or newer

This does not install a newer Plasmo Voice. A newer client reports that Plasmo
Voice is missing when the RPM server still uses the old incompatible protocol.

## RPM RolePlay installation

1. Quit Minecraft and RPM RolePlay.
2. Open Terminal in this repository.
3. Run:

   ```zsh
   ./rpm-macos/install.zsh
   ```

4. Start RPM RolePlay normally.

RPM removes unknown files from its `mods` directory and regenerates its Fabric
version JSON immediately before launch. The installer therefore stores the JAR
at `~/.pv-macos-mic-fix/` and injects it with Fabric Loader's
`fabric.addMods` JVM property. A LaunchAgent restores that property after login.

The JVM property is inherited by Java apps launched from Finder. A Mixin plugin
makes the JAR inert unless RPM's launcher marker exists and Fabric reports
Plasmo Voice exactly `2.0.9`, so other Fabric instances are not patched.

Uninstall:

```zsh
./rpm-macos/uninstall.zsh
```

More detail: [`rpm-macos/README.md`](rpm-macos/README.md).

## Prism Launcher installation

Put `dist/plasmo-macos-mic-fix-1.0.0.jar` in the instance's `mods` directory.
Keep the instance's original `plasmovoice-2.0.9.jar`. Remove any newer Plasmo
Voice override and any old updater script that restores it.

## Build

Requirements:

- Java 17 JDK (`javac` and `jar`)
- Plasmo Voice `2.0.9` JAR
- Fabric Sponge Mixin JAR
- Fabric Loader and ASM Tree JARs

On a Mac with RPM RolePlay and Prism Launcher installed, dependency discovery
is automatic:

```zsh
./build.zsh
```

Otherwise provide paths:

```zsh
PLASMOVOICE_JAR=/path/to/plasmovoice-2.0.9.jar \
MIXIN_JAR=/path/to/sponge-mixin.jar \
FABRIC_LOADER_JAR=/path/to/fabric-loader.jar \
ASM_TREE_JAR=/path/to/asm-tree.jar \
JAVAC=/path/to/jdk-17/bin/javac \
JAR_TOOL=/path/to/jdk-17/bin/jar \
./build.zsh
```

Outputs land in `dist/`. `BUILD-MANIFEST.txt` contains checksums and exact
target versions. The build never bundles or redistributes Plasmo Voice.

## Safety and scope

- Client only; server unchanged.
- No watchdog, microphone recording, networking, telemetry, or bundled Plasmo
  Voice classes.
- Loads inertly outside RPM or with any Plasmo Voice version other than `2.0.9`.
- Back up your RPM instance before testing unofficial mods.

## License

MIT. Plasmo Voice remains licensed and distributed by its own authors.
