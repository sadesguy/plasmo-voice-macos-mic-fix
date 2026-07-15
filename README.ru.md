# Исправление микрофона Plasmo Voice 2.0.9 для macOS

[English](README.md) | Русский

Неофициальное клиентское исправление на Fabric Mixin для Minecraft `1.20.4` и
Plasmo Voice `2.0.9` на macOS.

Мод:

1. исправляет инвертированное условие в `JavaxInputDevice.close()`;
2. закрывает текущее устройство ввода Java Sound/CoreAudio перед открытием нового.

Это точечный перенос исправлений из новых версий Plasmo Voice:

- [`626101f3`](https://github.com/plasmoapp/plasmo-voice/commit/626101f31f9530bb9f63eb80eb9bc2d1f2a949ce)
- [`56fbe69a`](https://github.com/plasmoapp/plasmo-voice/commit/56fbe69a565764fd58292a8874c9b64347dddc7b)

Связанный отчёт: [plasmo-voice#524](https://github.com/plasmoapp/plasmo-voice/issues/524).

## Совместимость

- macOS
- Minecraft **строго** `1.20.4`
- Fabric Loader `0.15.0` или новее
- Plasmo Voice **строго** `2.0.9`
- Java 17 или новее

Мод не заменяет и не включает Plasmo Voice. Fabric Loader отклонит
неподдерживаемую версию Minecraft или Plasmo Voice.

## Установка

1. Скачайте `plasmo-macos-mic-fix-1.0.1.jar` из последнего релиза или соберите его.
2. Поместите JAR в каталог `mods` экземпляра Fabric рядом с
   `plasmovoice-2.0.9.jar`.
3. Запустите экземпляр как обычно.

В Prism Launcher откройте экземпляр, выберите **Редактировать → Моды → Добавить
файл** и укажите JAR из каталога `dist/`.

## Сборка

Требования:

- Bash
- JDK Java 17 (`javac` и `jar`)
- JAR Plasmo Voice `2.0.9`
- JAR Fabric Sponge Mixin
- JAR Fabric Loader и ASM Tree

На Mac с установленными RPM RolePlay или Prism Launcher зависимости находятся
автоматически:

```bash
./build.sh
```

В остальных случаях укажите пути:

```bash
PLASMOVOICE_JAR=/path/to/plasmovoice-2.0.9.jar \
MIXIN_JAR=/path/to/sponge-mixin.jar \
FABRIC_LOADER_JAR=/path/to/fabric-loader.jar \
ASM_TREE_JAR=/path/to/asm-tree.jar \
JAVAC=/path/to/jdk-17/bin/javac \
JAR_TOOL=/path/to/jdk-17/bin/jar \
./build.sh
```

Скрипт очищает `build/` и `dist/`, затем создаёт один файл:

```text
dist/plasmo-macos-mic-fix-1.0.1.jar
```

## Безопасность и область действия

- Только клиент; сервер не изменяется.
- Нет записи микрофона, сетевого кода, телеметрии, watchdog или встроенных
  классов Plasmo Voice.
- Mixins активируются только с Plasmo Voice `2.0.9`.
- Перед тестированием неофициальных модов создайте резервную копию экземпляра.

## Лицензия

MIT. Plasmo Voice распространяется авторами на собственных условиях.
