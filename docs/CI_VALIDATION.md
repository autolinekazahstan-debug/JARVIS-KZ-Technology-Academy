# Автоматическая проверка Godot в GitHub Actions

## Назначение

Обойти отсутствие Godot executable в локальной рабочей среде без перехода на платные сервисы и без установки неизвестных сборочных плагинов. Workflow проверяет только исходный Godot-проект; он не собирает Android APK и не заменяет тестирование на реальном устройстве.

## Реализация

Файл: `.github/workflows/godot-validation.yml`

Триггеры:
- push в рабочую ветку проекта при изменении `godot/**` или самого workflow;
- pull request в `main` при изменении этих путей;
- ручной запуск через `workflow_dispatch`.

Ограничения разрешений:
- `contents: read`;
- нет доступа к secrets, публикации, релизам или изменению репозитория.

Проверки:
1. Checkout исходников через `actions/checkout`, закреплённый полным commit SHA.
2. Скачать официальный Godot 4.7.2-stable Linux x86_64.
3. Сверить SHA-256 скачанного архива: `cadd3204e728a35d3f13adb7fd0d7902636b79f6b95c40c265eb73b6c35329e4`.
4. Выполнить headless import/editor parse.
5. Выполнить краткий headless запуск главной сцены.

Источник версии и asset digest: официальный релиз Godot 4.7.2-stable — https://github.com/godotengine/godot/releases/tag/4.7.2-stable.

## Что эта проверка доказывает

При успешном run:
- скачан ожидаемый официальный релиз Godot;
- проект импортируется в Godot;
- доступные скрипты и главная сцена проходят headless запуск без фатальной ошибки.

Она НЕ доказывает:
- корректный внешний вид на физическом экране;
- работу сенсорного ввода на устройстве;
- Android export или наличие Android SDK/export templates;
- успешную установку APK;
- производительность 3D-персонажа на смартфоне.

## Текущий статус

Workflow добавлен в ветку PR №1 и повторно прочитан из GitHub. GitHub Actions фактически запустил workflow 11 раз на рабочей ветке; все 11 запусков завершились `success`, без failed runs. Последний run #11: https://github.com/autolinekazahstan-debug/JARVIS-KZ-Technology-Academy/actions/runs/47512759804. В нём подтверждены скачивание и SHA-256 проверка Godot 4.7.2, headless import/editor parse и headless запуск главной сцены. Это не является Android export, APK или тестом на физическом устройстве.
