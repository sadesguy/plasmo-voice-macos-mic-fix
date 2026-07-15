# Исправление микрофона Plasmo Voice 2.0.9 для macOS

[English](README.md) | Русский

Неофициальное клиентское исправление на Fabric Mixin для Minecraft `1.20.4` и
Plasmo Voice `2.0.9`, встроенного в RPM RolePlay.

Исправление не изменяет файлы модов, которыми управляет RPM. Оно:

1. исправляет инвертированное условие в `JavaxInputDevice.close()`;
2. закрывает текущее устройство ввода Java Sound/CoreAudio перед открытием нового.

Это точечный перенос исправлений из новых версий Plasmo Voice:

- [`626101f3`](https://github.com/plasmoapp/plasmo-voice/commit/626101f31f9530bb9f63eb80eb9bc2d1f2a949ce)
- [`56fbe69a`](https://github.com/plasmoapp/plasmo-voice/commit/56fbe69a565764fd58292a8874c9b64347dddc7b)

Связанный отчёт: [plasmo-voice#524](https://github.com/plasmoapp/plasmo-voice/issues/524).

## Совместимость

- macOS
- Minecraft `1.20.4`
- Fabric Loader `0.15.0` или новее
- Plasmo Voice **строго** `2.0.9`
- Java 17 или новее

Исправление не устанавливает новую версию Plasmo Voice. Новый клиент сообщает,
что Plasmo Voice отсутствует, если сервер RPM всё ещё использует старый
несовместимый протокол.

## Установка в RPM RolePlay

1. Закройте Minecraft и RPM RolePlay.
2. Откройте Terminal в папке этого репозитория.
3. Выполните:

   ```zsh
   ./rpm-macos/install.zsh
   ```

4. Запустите RPM RolePlay как обычно.

Перед запуском RPM удаляет неизвестные файлы из каталога `mods` и заново создаёт
JSON версии Fabric. Поэтому установщик хранит JAR в `~/.pv-macos-mic-fix/` и
подключает его через JVM-свойство Fabric Loader `fabric.addMods`. LaunchAgent
восстанавливает это свойство после входа в систему.

JVM-свойство наследуется Java-приложениями, запущенными из Finder. Mixin-плагин
отключает исправление, если отсутствует маркер лаунчера RPM или Fabric сообщает
версию Plasmo Voice, отличную от `2.0.9`. Поэтому другие сборки Fabric не
изменяются.

Удаление:

```zsh
./rpm-macos/uninstall.zsh
```

Подробнее: [`rpm-macos/README.md`](rpm-macos/README.md).

## Установка в Prism Launcher

Поместите `dist/plasmo-macos-mic-fix-1.0.0.jar` в каталог `mods` экземпляра.
Оставьте исходный `plasmovoice-2.0.9.jar`. Удалите замену на новую версию Plasmo
Voice и старый скрипт обновления, если он восстанавливает эту замену.

## Сборка

Требования:

- JDK Java 17 (`javac` и `jar`)
- JAR Plasmo Voice `2.0.9`
- JAR Fabric Sponge Mixin
- JAR Fabric Loader и ASM Tree

На Mac с установленными RPM RolePlay и Prism Launcher зависимости находятся
автоматически:

```zsh
./build.zsh
```

В остальных случаях укажите пути:

```zsh
PLASMOVOICE_JAR=/path/to/plasmovoice-2.0.9.jar \
MIXIN_JAR=/path/to/sponge-mixin.jar \
FABRIC_LOADER_JAR=/path/to/fabric-loader.jar \
ASM_TREE_JAR=/path/to/asm-tree.jar \
JAVAC=/path/to/jdk-17/bin/javac \
JAR_TOOL=/path/to/jdk-17/bin/jar \
./build.zsh
```

Результаты сохраняются в `dist/`. Файл `BUILD-MANIFEST.txt` содержит контрольные
суммы и точные целевые версии. Сборка не включает и не распространяет Plasmo
Voice.

## Безопасность и область действия

- Только клиент; сервер не изменяется.
- Нет watchdog, записи микрофона, сетевого кода, телеметрии или встроенных
  классов Plasmo Voice.
- Вне RPM или с любой версией Plasmo Voice, кроме `2.0.9`, исправление неактивно.
- Перед тестированием неофициальных модов создайте резервную копию экземпляра RPM.

## Лицензия

MIT. Plasmo Voice распространяется авторами на собственных условиях.
