# JARVIS KZ Technology Academy — handoff checkpoint

Дата фиксации: 2026-12-05
Репозиторий: https://github.com/autolinekazahstan-debug/JARVIS-KZ-Technology-Academy
Рабочая ветка: `feat/jarvis-3d-blockout-pipeline`
PR: https://github.com/autolinekazahstan-debug/JARVIS-KZ-Technology-Academy/pull/2

Этот файл — точка возврата. Перед продолжением читать его и актуальный [3D production blueprint](JARVIS_3D_PRODUCTION_BLUEPRINT.md). Не восстанавливать этап по переписке и не считать незавершённые проверки пройденными.

## Неизменяемые решения
- Визуальный канон Джарвиса утверждён и не меняется без прямого согласования.
- Источник истины: `assets/character/jarvis-approved-concept.webp`.
- Джарвис: живое доброжелательное человеческое лицо, тёмные волосы, роботизированный тёмно-графитовый/чёрный костюм, серебряная броня, голубые световые детали и золотые акценты.
- Нельзя подменять лицо шлемом/безликой механической головой или делать обычного человека без роботизированного костюма.
- PR #2 оставлять open + draft. Не сливать без прямого разрешения пользователя.
- Не менять видимость репозитория, secrets, permissions и не запускать непроверенный сторонний код.
- Бесплатные/open-source инструменты в приоритете; проверять лицензии.
- Blender blockout — только техническая заготовка, не финальная модель.

## Что уже записано в GitHub
- `tools/blender/build_jarvis_blockout.py`: генератор редактируемой сцены, provisional rig, actions Idle/Greeting, экспорт GLB; добавлены ранние ориентиры лица.
- `tools/blender/validate_jarvis_blockout.py`: проверка рига, mesh parts, actions и структуры GLB; исправляется и усиливается после анализа CI.
- `.github/workflows/jarvis-blender-validation.yml`: скачивание официального Blender 4.2.23 LTS, проверка SHA-256, генерация, валидация, загрузка артефактов.
- `docs/JARVIS_3D_PRODUCTION_BLUEPRINT.md`: подробные этапы производства, критерии приёмки и фактический статус.
- `docs/OPEN_SOURCE_3D_TOOLCHAIN_AUDIT.md`: аудит инструментов и лицензий.
- `docs/PROJECT_STRATEGY.md`: общая стратегия проекта.

## Важная история CI, чтобы не повторять ошибку
- Run #14: https://github.com/autolinekazahstan-debug/JARVIS-KZ-Technology-Academy/actions/runs/47518815557 завершился success. Он подтвердил генерацию `.blend` и GLB, но выполнялся до усиления проверки parenting.
- Run #18: https://github.com/autolinekazahstan-debug/JARVIS-KZ-Technology-Academy/actions/runs/47519175447 формально завершился success, но его лог содержал SyntaxError в валидаторе: проверка parenting была вставлена с буквальными `\\n`. Поэтому зелёный статус run #18 НЕ доказывает прохождение валидации. Артефакт run #18 ID `15931863404` нельзя считать принятой моделью.
- Коммит `9771ab3bfb2d28840506bc3e6d2d566ed299d893` не устранил буквальные escape-последовательности полностью.
- Коммит `51e6722c8e58a9b5e8186480db460b76c1ab3dfe` добавил `--python-exit-code 1`. Это сработало: следующий run #? (ID `47519588761`) теперь честно завершился failure на SyntaxError в validator, а не ложно зелёным.
- Исправление валидатора окончательно сделано в commit `68602b7072aead82ee2fd1708cf0698ea493f27c`: повреждённая строка заменена корректным многострочным Python assertion.
- Исправленный CI run #25 для commit `68602b7072aead82ee2fd1708cf0698ea493f27c` проверен: в логе есть `JARVIS_BLOCKOUT_VALIDATION_PASSED`, SyntaxError/traceback в validation step отсутствуют.

## Текущее состояние на момент handoff
- Последний commit с исправлением валидатора: `68602b7072aead82ee2fd1708cf0698ea493f27c`.
- Последний CI run, который проверял усиленный fail-on-error, `47519588761`, завершился failure ожидаемым образом из-за SyntaxError; этот дефект уже исправлен новым коммитом.
- Исправленный CI run #25: success — https://github.com/autolinekazahstan-debug/JARVIS-KZ-Technology-Academy/actions/runs/47519656476
- В validation log присутствует явная строка `JARVIS_BLOCKOUT_VALIDATION_PASSED`.
- Подтверждено: 43 Blender meshes; 43 GLB meshes; 1 skin; actions `JARVIS_Greeting` и `JARVIS_Idle` присутствуют в .blend и GLB; GLB размер 1,992,172 bytes.
- Artifact ID `15931719742`; SHA-256 ZIP `8aa8ab7d6aff39d4ce404a84e46ef995a242242805deff2526d46cdd029573e8`; хранится до 2027-01-04 12:26:54 UTC.
- Этот успех подтверждает структурную генерацию и проверку Blender/GLB, но не визуальную приёмку и не импорт в Godot.
- Артефакт run #25 подтверждён и скачан; локальный SHA-256 совпал с digest GitHub.
- Импорт GLB в Godot 4.7.2 пока не подтверждён. Для проверки создан отдельный проект `godot-smoke/` и headless smoke-test script.
- Нет проверки внешнего вида на соответствие concept sheet.
- Нет production skinning, high-poly, shape keys/мимики и Android-профилирования.
- APK не следует объявлять готовым на основании Blender CI.

## Следующие действия — строго по порядку
1. Проверить последний GitHub Actions run для ветки и commit `51e6722c8e58a9b5e8186480db460b76c1ab3dfe`.
2. Открыть логи шага validation. Требовать явную строку `JARVIS_BLOCKOUT_VALIDATION_PASSED`; проверить, что отсутствуют SyntaxError/traceback и что parenting всех mesh parts действительно проходит.
3. Если CI падает — диагностировать точный лог, исправить на этой ветке и повторить. Если CI зелёный, но validation marker отсутствует, считать проверку неподтверждённой.
4. Скачать артефакт успешного запуска и зафиксировать ID, размер и SHA-256 в этом checkpoint и blueprint.
5. Создать отдельную тестовую сцену Godot 4.7.2; проверить импорт GLB, armature, материалы и actions `JARVIS_Idle`/ `JARVIS_Greeting`.
6. Сделать визуальную проверку против утверждённого concept sheet, затем улучшать лицо, броню, PBR, риг и деформации, не меняя канон.
7. После доказательной проверки обновить PR #2. Не сливать.

## Критерии готовности
Называть 3D-персонажа готовым только после визуального соответствия концепту, качественного skinning/деформаций, проверенных Idle/Greeting в Blender и Godot, проверки материалов, лицевой мимики по плану и тестирования производительности на целевом Android-устройстве. CI success сам по себе не равен готовому персонажу.


## Дополнение: Godot CI dispatch и текущий блокер

- Workflow `.github/workflows/jarvis-blender-validation.yml` очищен от дублированного upload-artifact step в commit `27a8b0cae6b5762963a86ca1888011e40e84121d`.
- Godot smoke-test script дополнительно исправлен в commit `60cfdb17942d07ffdb5b2786bf656ee79dfdece3`: теперь он принимает как точное имя анимации, так и имя с префиксом AnimationLibrary, который может добавлять импортёр Godot.
- Отдельный проект `godot-smoke/` и тестовый скрипт сохранены отдельно от основной сцены.
- Попытка вручную запустить workflow через GitHub Actions UI остановилась на истёкшей форме входа GitHub. Запуск не был отправлен; это не результат теста.
- GitHub connector не вернул workflow run для последних commit SHA. Поэтому Godot import/runtime остаётся НЕПРОВЕРЕННЫМ. Не считать наличие smoke-test script доказательством успешного импорта.
- Ссылка на workflow: https://github.com/autolinekazahstan-debug/JARVIS-KZ-Technology-Academy/actions/workflows/jarvis-blender-validation.yml
- Следующий операционный шаг: пользователь должен авторизоваться в GitHub в доступном браузере, затем workflow можно вручную запустить через Actions → Jarvis Blender blockout validation → Run workflow → branch `feat/jarvis-3d-blockout-pipeline`. После запуска проверить job logs и требовать маркер `JARVIS_GODOT_SMOKE_TEST_PASSED`.

- Дополнительно исправлены path filters workflow: изменения в `godot-smoke/**` теперь запускают проверку и на push, и на pull_request. Commit: `bd0b68c7f321f7bafe36d26e7f1b0f80b4861ab0`. Проверка привязанных workflow runs по SHA пока не вернула run; фактический CI результат не подтверждён.


## Godot 4.7.2 smoke-test — УСПЕШНО (2026-12-05)

- GitHub Actions run #40: https://github.com/autolinekazahstan-debug/JARVIS-KZ-Technology-Academy/actions/runs/47521739984
- Workflow job завершился с conclusion `success`; все шаги, включая импорт GLB, runtime smoke test и загрузку артефакта, завершились успешно.
- В `godot-import.log` импорт GLB завершён с `[ DONE ]`, без ошибок импорта.
- В `godot-smoke.log` присутствует `JARVIS_GODOT_SMOKE_TEST_PASSED`.
- Подтверждено в Godot 4.7.2: 1 Skeleton3D, 18 bones, 43 MeshInstance3D, 1 AnimationPlayer; обе анимации `JARVIS_Greeting` и `JARVIS_Idle` обнаружены.
- Blender validator также выдал `JARVIS_BLOCKOUT_VALIDATION_PASSED`: 43 meshes, 1 skin, обе анимации в GLB.
- Artifact ID: `15933741886`; ZIP size 777,566 bytes; SHA-256 `5c70a21b051b4c87510c56d00d94ee1a02b6d6a84586604e6f5c0dd56cc26daf`; expires 2027-01-04 12:50:30 UTC.
- ZIP скачан и SHA-256 локально перепроверен; содержит .blend, .glb и четыре лога (Blender build/validation, Godot import/smoke).
- Этот результат подтверждает структурный импорт GLB и запуск обеих анимаций в Godot. Он НЕ подтверждает визуальное соответствие концепту, production-качество геометрии/скиннинга, мимику, производительность Android или готовность APK.

### Следующий этап после успешного smoke-test

1. Выполнить визуальную приёмку модели против утверждённого concept sheet.
2. Улучшать геометрию лица, волосы, броню, пропорции и материалы без изменения утверждённого визуального канона.
3. Добавить тесты материалов и назначения материалов mesh parts в Blender/GLB validation.
4. Отдельно проверить деформации суставов и выразительность Greeting; smoke-test не является визуальной проверкой.
5. Сохранять PR #2 открытым и draft; не сливать без прямого разрешения пользователя.


## Визуальная проверка и следующий modeling pass — 2026-12-05

- Run #49 success: https://github.com/autolinekazahstan-debug/JARVIS-KZ-Technology-Academy/actions/runs/47522160415
- Artifact ID `15933368379`, SHA-256 `9303d9c838d39d2a37ad8bea6a4061d183831f6bf5e6dd73d076d6ee318f38e7`; ZIP скачан и checksum совпал с GitHub digest.
- В артефакте подтверждены Blender scene, GLB, Blender/Godot logs и PNG previews спереди/3-4.
- Визуально осмотрены оба PNG. Текущий персонаж остаётся грубым блочным blockout и не проходит визуальную приёмку: схематичное лицо, прямоугольный торс, упрощённые конечности.
- Run #49 подтверждает технический рендер и Godot smoke-test, но не визуальное сходство с эталоном.
- Commit `0bb1aa1c13bd7feb4f1cd0c2ac2835c720d34ab8`: уточнение геометрии головы/лица/волос, сглаживание сфер, дополнительные сегменты грудной и плечевой брони и циановые линии.
- Commit `bf9c40d0cb62140961c30d2cd9c49a5a5adde561`: Blender/GLB validator проверяет шесть обязательных материалов и их назначение.
- Run #51 завершился до генерации из-за HTTP 403 при загрузке официального Blender archive; это внешний сбой загрузки, а не ошибка генератора.
- Commit `9e920f080f0a50593c0952846666daf180815f55` добавил повторные попытки для временных ошибок скачивания.
- Commit `546e1854b3d765b7ca9cca82dfbf4990672803c9` расширил набор preview-ракурсов до front, three-quarter, profile, back и back-three-quarter.
- Blueprint обновлён: `docs/JARVIS_3D_PRODUCTION_BLUEPRINT.md`.
- PR #2 body обновлён, PR оставлен open + draft. Никаких merge действий не выполнялось.

### Активные CI-проверки
- Run #58 (PR event) на commit `a572b579d5fa8d07d12f18aa43fabdf7028a5863` проходил генерацию и material validation; на последней проверке выполнялся preview render.
- Run #59 на commit `546e1854b3d765b7ca9cca82dfbf4990672803c9` проверяет расширенный набор из пяти ракурсов.
- Не объявлять новый modeling pass принятым до успешного CI, скачивания artifact и визуального просмотра всех пяти PNG.


## Run #58 — обновлённая геометрия и проверка материалов

- Run #58 success: https://github.com/autolinekazahstan-debug/JARVIS-KZ-Technology-Academy/actions/runs/47522694840
- Artifact ID `15934065103`; ZIP SHA-256 `887322a0268f67ac3cf314f71fe2aa160804e9e4f388ded2ae39caff6fd9a553`; локальная проверка совпала с GitHub digest.
- Новый генератор создал 66 mesh parts (ранее 43), 1 skin, 18 bones, 2 actions.
- Blender validator подтвердил все шесть обязательных материалов и их назначение; в GLB присутствуют 6 материалов.
- Godot 4.7.2 импортировал GLB и выдал `JARVIS_GODOT_SMOKE_TEST_PASSED`: 66 MeshInstance3D, 18 bones, 2 animations.
- Артефакт run #58 содержит только два ракурса, поскольку был создан до расширения renderer до пяти views.
- Визуальный осмотр run #58 выявил слишком выпуклые элементы волос/глаз/челюсти. Следующий commit `2cb5e4e8a0c36e72ebe3a86bb380ac533cc7174c` уменьшил выступающие детали лица, удалил лишние hair clumps, смягчил торс и пересмотрел roughness/metallic материалов.
- Commit `546e1854b3d765b7ca9cca82dfbf4990672803c9` добавил пять ракурсов: front, three-quarter, profile, back, back-three-quarter.
- Официальный Blender mirror service `mirror.blender.org` заменил нестабильный download endpoint; SHA-256 manifest verification сохранена.
- Текущий контрольный запуск на актуальном коде: run #66, commit `2cb5e4e8a0c36e72ebe3a86bb380ac533cc7174c`: https://github.com/autolinekazahstan-debug/JARVIS-KZ-Technology-Academy/actions/runs/47522987127
- Run #65 проверяет пятиракурсный preview на предыдущем facial pass: https://github.com/autolinekazahstan-debug/JARVIS-KZ-Technology-Academy/actions/runs/47522909610
- Оба запуска на момент checkpoint ещё выполнялись. Не считать последний facial refinement и пятиракурсную проверку принятыми до успешных логов, артефакта и просмотра изображений.
