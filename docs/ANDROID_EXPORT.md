# Android debug APK export

## Что подготовлено

- Добавлен `godot/export_presets.cfg` с отдельным Android debug preset.
- Пакет: `kz.jarvis.technologyacademy`.
- Имя приложения: `JARVIS KZ Technology Academy`.
- Версии min/target SDK не переопределяются в preset: Godot сообщает, что эти параметры доступны только при включённом Gradle build. Для первого debug APK используются значения официального стандартного Android template.
- Для первого тестового APK включена только архитектура ARM64.
- Релизный keystore и пароли не добавляются в репозиторий; сборка предназначена только для debug-проверки.
- `.gitignore` исключает локальные `.godot/`, `build/`, APK/AAB и локальные export credentials.

## Среда GitHub Actions

Проверка runner подтвердила:
- OpenJDK 17 доступен.
- Android SDK root: `/usr/local/lib/android/sdk`.
- Android platform-tools присутствуют.
- Android Platform 35 присутствует.
- Android Build Tools 35.0.1 присутствуют.
- NDK 28.1.13356709 отсутствовал на стандартном runner; workflow устанавливает его и CMake официальным `sdkmanager`.

Требования соответствуют официальной документации Godot 4.7: OpenJDK 17, Android SDK Platform 35, Build Tools 35.0.1, NDK 28.1.13356709 и CMake 3.10.2.4988404. Для Android также включён обязательный импорт ETC2/ASTC текстур в `godot/project.godot`.

## Почему APK экспорт запускается вручную

Официальный пакет export templates Godot 4.7.2 имеет размер около 1.28 GB. Чтобы не скачивать его на каждом push/PR и не тратить время runner без необходимости, скачивание, SHA-256 проверка и APK export выполняются только при ручном запуске workflow через `workflow_dispatch`.

Используется официальный файл:
`Godot_v4.7.2-stable_export_templates.tpz`

SHA-256:
`f298490b8d44d934be425a5a65a51bf15f422428b229a06a6e11d9ffea248011`

Workflow:
`.github/workflows/godot-validation.yml`

## Как запустить APK export

Есть два способа:

**Через GitHub Actions UI**
1. Открыть https://github.com/autolinekazahstan-debug/JARVIS-KZ-Technology-Academy/actions/workflows/godot-validation.yml.
2. Нажать **Run workflow**, выбрать ветку `docs/lock-jarvis-approved-design` и запустить workflow.

**Через уже подключённый GitHub write-доступ (резервный способ)**
- Push должен содержать изменение `docs/ANDROID_EXPORT.md` или `godot/**` и commit message с маркером `[build-apk]`.
- Workflow проверяет этот маркер и выполняет Android export только для такого push. Обычные push/PR не скачивают тяжёлый Android export templates архив.
- Этот способ не обходит права GitHub: он использует уже разрешённую запись в рабочую ветку через GitHub connector.

После успешного завершения открыть run и скачать artifact `jarvis-kz-academy-debug-apk`.

Артефакт хранится 7 дней. Это debug APK для установки и проверки, не релизная сборка и не опубликованное приложение.

## Что ещё потребуется после экспорта

- Установить APK на реальное Android-устройство и пройти ручной тест.
- Проверить запуск, масштабирование портретного UI, навигацию, звук-переключатель и локальное сохранение.
- Проверить разрешения и поведение на целевых версиях Android.
- Не считать APK полностью готовым, пока не проверен на устройстве.

## Последняя попытка и исправления

Первый ручной export дошёл до скачивания и SHA-256 проверки 1.28 GB официальных export templates и установки NDK/CMake, но Godot отклонил preset по двум пунктам:
- min/target SDK нельзя задавать, пока отключён Gradle build;
- для Android обязателен импорт ETC2/ASTC.

Исправлено: SDK overrides удалены, включён `rendering/textures/vram_compression/import_etc2_astc=true`. Следующий push с маркером `[build-apk]` повторит export. Предыдущая попытка не создала APK.

## Ограничения

Наличие export preset и workflow не означает, что APK уже собран. **APK собран успешно.** Push-trigger `[build-apk]` запустил run #42: https://github.com/autolinekazahstan-debug/JARVIS-KZ-Technology-Academy/actions/runs/47514153512. Godot 4.7.2 выполнил Android export, подписал и проверил APK. Создан artifact `jarvis-kz-academy-debug-apk`, 28,037,094 байт (ZIP артефакта); внутри APK размером 28,259,004 байт. SHA-256 APK: `c24d604aa002a990d9c87f11ab1a918ce52b54d843d5bd304583e533927a77cb`. Артефакт GitHub хранится до 2026-12-12 11:23 UTC. APK также скачан из artifact и проверен локально как Android package; `unzip -t` не обнаружил повреждений.

**Статус:** debug APK собран, но ещё не установлен и не протестирован на физическом Android-устройстве. В нём пока текстовая заглушка вместо 3D-модели, а аудио/голос не подключены.


## Интеграция 3D-персонажа в приложение (2026-12-05)

- Android build workflow использует тот же проверенный Blender 4.2.23 LTS generator, что и отдельный 3D pipeline.
- GLB генерируется во временной директории CI, после чего копируется в `godot/assets/jarvis_blockout.glb` перед импортом Godot и APK export. Бинарный GLB не дублируется в Git-истории.
- Экран приветствия и главная страница создают 3D-сцену в `SubViewport`: камера, ключевой и заполняющий свет, тёмное окружение и экземпляр импортированной GLB-сцены.
- Если ассет отсутствует в обычной локальной сборке, остаётся безопасная текстовая заглушка; CI APK build обязан сгенерировать GLB до импорта.
- Используется только текущая техническая blockout-модель. Она не считается финальной визуальной моделью и не заменяет утверждённый концепт.

Новый интеграционный commit: `143187e6b2450641a760172ff0a635c234adcea1`.
Проверочный workflow run #47: https://github.com/autolinekazahstan-debug/JARVIS-KZ-Technology-Academy/actions/runs/47547980964

**Проверка APK после интеграции:** выполняется. До завершения run и проверки artifact новый APK не считается собранным.


## Mobile UI and live Jarvis animation correction — 2026-12-05

The first Android build was technically exportable but failed the intended visual/product quality bar: typography was too small, the screens were generic, and the 3D character was not being driven by an animation controller. This is recorded as a rejected user-facing build, not an accepted milestone.

Changes in the follow-up pass:
- Reworked the mobile UI hierarchy with width-scaled typography, larger touch targets, scroll-safe layouts, stronger contrast, and card/button styling.
- Increased the character stage prominence and adjusted camera framing and lighting.
- Camera orientation is now set after the camera is attached to the active scene tree, removing the prior Node-not-inside-tree warnings.
- The GLB AnimationPlayer is discovered recursively and starts JARVIS_Greeting on welcome, then returns to JARVIS_Idle; home screens start the idle clip. Subtle stage motion supplements the rig animation.
- Smoke tests now require the imported GLB, AnimationPlayer, JARVIS_Greeting/JARVIS_Idle clips, and active playback. A passing navigation-only test is no longer sufficient.

The regenerated APK from this commit is a new candidate for device review, not yet visually accepted. The procedural character is still a blockout and must not be presented as the final approved character design. Real-device and visual review remain required.


## Проверка улучшенной Android-сборки — 2026-12-05 (Run #51)

- Workflow run #51 завершился success: https://github.com/autolinekazahstan-debug/JARVIS-KZ-Technology-Academy/actions/runs/47548915545
- Commit: `3df5dfaff86eb4c6ed82247d01744ba811770ac7`.
- Все CI steps завершились успешно: генерация GLB, импорт/проверка Godot, headless запуск, Android export, upload APK и smoke tests.
- Smoke test вывел `JARVIS_3D_ANIMATION_TEST_PASSED: JARVIS_Greeting` и подтвердил активное воспроизведение анимации, навигацию и сохранение прогресса.
- Artifact ID: `15944950994`; ZIP artifact: 30,944,581 bytes; срок хранения до 2026-12-12 17:38 UTC.
- Внутренний APK: 31,175,567 bytes; SHA-256: `c963e83b6c89282e19b20ee8ca7b07973cb071887461225e0f513a5f7a85c791`.
- APK archive inspection confirms `lib/arm64-v8a` and imported GLB scene resource (2,909,422 bytes).
- Export log reports missing project icon; это не остановило экспорт, но иконку приложения нужно добавить до следующего пользовательского релиза.
- Headless CI не заменяет установку и визуальную проверку на физическом телефоне. Проверка размера текста, реальной плавности анимации и внешнего вида на устройстве остаётся обязательной. Blockout не считается финальной моделью.

**Статус:** новая debug-сборка технически собрана и прошла headless smoke tests; ожидает ручной проверки на Android-устройстве. Предыдущая сборка Run #47 остаётся отклонённой.
