# RPM RolePlay macOS integration

RPM continuously restores its managed `mods` directory and regenerates its
Fabric version JSON immediately before launching. Editing either location does
not persist long enough for Fabric to discover an extra mod.

`install.zsh` instead:

1. copies the compiled hotfix to `~/.pv-macos-mic-fix/`;
2. stores the current per-user `JAVA_TOOL_OPTIONS` value;
3. adds `-Dfabric.addMods=<external-jar>` through the user launch environment;
4. installs a LaunchAgent that restores the property after login or changes;
5. removes the property automatically if RPM removes Plasmo Voice `2.0.9`.

RPM's mod JARs and version JSON are not changed. The external path contains no
spaces because the JVM option parser requires one unbroken property value.

`JAVA_TOOL_OPTIONS` is inherited by Java programs started from Finder. Other
Java programs ignore the unknown system property. Other Fabric instances may
discover the JAR, so the included Mixin plugin applies the patch only when both
conditions are true:

- RPM's `app.launcher.rpm` system property is present;
- Fabric reports Plasmo Voice exactly `2.0.9`.

The helper uses only built-in macOS tools: `zsh`, `launchctl`, and `shasum`.

## Custom RPM app location

Pass the app path to both scripts:

```zsh
./rpm-macos/install.zsh /path/to/RPM-RolePlay.app
./rpm-macos/uninstall.zsh /path/to/RPM-RolePlay.app
```

## Verify

Fully quit Minecraft and RPM RolePlay after installation, then reopen RPM.
`logs/latest.log` should contain:

```text
- plasmo_macos_mic_fix 1.0.0
```

It should also still contain:

```text
- plasmovoice 2.0.9
```
