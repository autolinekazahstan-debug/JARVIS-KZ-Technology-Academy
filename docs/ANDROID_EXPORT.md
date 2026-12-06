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

## Когда запускается APK export

Официальный пакет export templates Godot 4.7.2 имеет размер около 1.28 GB. Чтобы не скачивать его на каждом push/PR, Android export запускается только по явному запросу: через `workflow_dispatch` либо push-коммитом с маркером `[build-apk]`. Обычные push пропускают job, а PR выполняет Godot validation без тяжёлого Android export.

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
2. Нажать **Run workflow**, выбрать актуальную рабочую ветку (например, `feat/eon-automotive-cockpit-world`) и запустить workflow.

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


## Current automotive-stage build attempt — 2026-12-06

- The current automotive implementation is on the draft PR #14 branch, stacked on PR #13. Do not merge either PR as part of this build attempt.
- A baseline-preservation commit was created on the PR #14 branch, but it did not trigger Actions because `docs/IMPLEMENTATION_BASELINE.md` is not included in the workflow's push path filters.
- The existing workflow explicitly supports Android export for a `push` whose commit message contains `[build-apk]`, provided the changed path matches its filters. This document is included in those filters.
- The next commit records this trigger correction and requests a fresh Godot validation plus ARM64 debug APK export. Record success only after the run completes and the artifact is fetched and inspected.
- Historical APK evidence above belongs to an earlier project revision. It is not evidence that the current PR #14 automotive cockpit build has been exported or tested.


## Current build request — 2026-12-06

- The workflow queue fix is committed as `79dff5ff8ff7f5fefd5223789cc591c990f2b954`: stale validations are superseded by concurrency, and ordinary push events skip the validation job.
- This commit updates the export instructions and uses the documented `[build-apk]` push trigger to request a fresh ARM64 debug APK for the current automotive PR branch.
- Expected artifact name: `jarvis-kz-academy-debug-apk` (7-day retention).
- Do not treat the prior historical APK hashes as evidence for this revision. Verify the new artifact and APK package contents before sharing a download link.


## EON visual upgrade APK request — 2026-12-06

- Build target: draft PR #17, branch `visual/eon-cosmos-portals-vehicle`.
- This revision layers the portrait-framed deep-space star field, animated nebula/plasma energy spheres, portal travel polish and detailed exterior vehicle silhouette over the tested automotive cockpit and lesson interactions.
- Preserve the approved EON visual canon in `docs/JARVIS_VISUAL_REFERENCE.md`; do not replace the white pearlescent floating companion, black oval face, cyan eyes or subtle gold Kazakh ornament.
- Preserve all seven academy directions, the portal return path, the automotive 3D cockpit, five infotainment touch actions, practical lessons and local progress.
- This commit explicitly requests Godot 4.7.2 validation and Android ARM64 debug APK export for this exact branch. A successful result must include passing import/parse, main-scene startup, smoke test, export, uploaded artifact and APK package inspection.
- The PR remains draft and unmerged. Do not merge automatically. A successful CI build is not a substitute for visual testing on the user's Xiaomi Note 11S.


## NEON launcher icon pipeline

The Android build workflow downloads the user-generated NEON icon and its transparent BiRefNet foreground cutout from the Kolbo CDN, then creates the legacy 192×192 icon and 432×432 adaptive foreground/background assets before Godot import. No API key or runtime network request is required by the installed APK. The original binary source is hosted by Kolbo and is not yet committed to this repository.
