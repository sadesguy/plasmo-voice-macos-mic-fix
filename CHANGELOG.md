# Changelog

## 1.0.1 - 2026-07-15

- Replace zsh tooling and RPM integration helpers with one Bash build script.
- Produce only the ready-to-install mod JAR in `dist/`.
- Enable the fix in any compatible Fabric client with Plasmo Voice 2.0.9.

## 1.0.0 - 2026-07-15

- Backport corrected Java Sound input close condition from Plasmo Voice.
- Close old input before settings opens a replacement.
- Add persistent RPM RolePlay macOS installer using external Fabric mod loading.
- Scope RPM injection with a launcher/version-aware Mixin plugin.
