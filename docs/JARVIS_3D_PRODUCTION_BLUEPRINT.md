# Производственный план 3D-персонажа Джарвиса

Статус: подготовка воспроизводимого Blender blockout-конвейера. Это техническая заготовка, а не финальная модель и не замена утверждённого концепта.

## Неизменяемый источник истины

- Основной эталон: `assets/character/jarvis-approved-concept.webp`.
- Полное описание: `docs/JARVIS_VISUAL_REFERENCE.md`.
- Технические ракурсы и дополнительные позы: `docs/JARVIS_VISUAL_REFERENCE_LIBRARY.md`.
- Внешность не меняется: живое дружелюбное человеческое лицо, короткие тёмные волосы, тёмный графитовый/чёрный роботизированный костюм, серебряные бронепанели, голубые световые элементы и небольшие золотые акценты.
- Никаких шлемов вместо лица, оружия, военной атрибутики или отдельных «версий» персонажа для разных учебных направлений.

## Этапы производства

### 1. Blockout и пропорции
- Собрать в Blender гуманоидную заготовку полного роста из отдельных редактируемых частей.
- Разделить лицо/голову, шею, грудной корпус, таз, плечевые и локтевые узлы, предплечья, кисти, бёдра, колени и голени.
- Проверить силуэт спереди, сбоку и в 3/4 с наложением утверждённых референсов.
- Не считать примитивную геометрию финальным качеством лица, брони или материалов.

### 2. Высокодетализированная модель
- Уточнить человеческую анатомию лица и причёску по утверждённому листу.
- Смоделировать сегментированную броню и гибкие сочленения, сохраняя пропорции и силуэт.
- Создать отдельные PBR-материалы: матовый графит, чёрный композит, серебристый металл, циановое свечение и золотые акценты.
- Эмблему JARVIS KZ разместить на груди без изменения общей конструкции костюма.

### 3. Риг и деформации
- Единая armature: root, pelvis, spine, chest, neck, head, плечи, локти, кисти, пальцы, бёдра, колени и стопы.
- Для финальной модели использовать skinning/веса, а не жёсткое прикрепление всех частей к костям.
- Проверить плечи, локти, запястья, шею, таз и колени в крайних, но естественных положениях.
- Лицевую мимику подключать отдельным этапом через shape keys или совместимый механизм.

### 4. Минимальный набор анимаций
1. `idle`: дыхание, лёгкое движение корпуса, моргание.
2. `greeting`: спокойное поднятие руки и короткое приветственное движение кистью.
3. `listening`: внимательная поза.
4. `thinking`: короткая нейтральная реакция.
5. `success`: короткий позитивный жест.
6. Дополнительные жесты: объяснение указательным пальцем, одобрение двумя большими пальцами, смех, удивление, руки скрещены.

Для первого импорта в Godot обязательны только `idle` и `greeting`. Остальные не блокируют MVP.

### 5. Экспорт и интеграция
- Основной обменный формат: GLB/glTF 2.0.
- Применить трансформации, проверить единицы измерения, ориентацию, origin и названия объектов.
- Экспортировать armature, mesh, PBR materials, textures и actions.
- Импортировать GLB в отдельную тестовую сцену Godot 4.7.2.
- Проверить проигрывание обеих анимаций и отсутствие пропавших материалов.
- Сделать мобильный профиль текстур и геометрии после проверки исходного качества.

## Критерии приёмки

Модель принимается только если:
- узнаваемо совпадает с утверждённым персонажем на видах спереди, 3/4 и сбоку;
- лицо остаётся человеческим, открытым и доброжелательным;
- костюм явно роботизированный и сохраняет все ключевые цветовые акценты;
- риг не ломает плечи, локти, кисти, шею и колени;
- `idle` и `greeting` воспроизводятся в Blender и Godot;
- лицензии и происхождение модели, текстур и дополнительных ресурсов задокументированы;
- Android-производительность проверена на реальном целевом устройстве.

## Что создаёт текущий скрипт

`tools/blender/build_jarvis_blockout.py` — процедурный blockout из базовой геометрии с отдельными материалами и простой armature-анимацией. Он нужен для ранней проверки масштаба, структуры сцены, экспорта и интеграции. Он **не является** финальным персонажем, не воспроизводит детальное лицо/броню концепта и не должен подменять ручное моделирование или проверенную качественную модель.

## Бесплатные инструменты и собственный код

Аудит кандидатов, лицензий и архитектуры: [OPEN_SOURCE_3D_TOOLCHAIN_AUDIT.md](OPEN_SOURCE_3D_TOOLCHAIN_AUDIT.md). Первый воспроизводимый генератор blockout: [build_jarvis_blockout.py](../tools/blender/build_jarvis_blockout.py). Скрипт рассчитан на Blender 4.2+ и должен быть запущен/проверен в Blender перед признанием результата рабочим.

## Фактический статус на 2026-12-05 (обновлено)

### Подтверждено
- Утверждённый концепт-лист остаётся источником истины: `assets/character/jarvis-approved-concept.webp`. Канон внешности не менялся.
- Генератор создаёт редактируемую сцену Blender, provisional armature и GLB.
- Исправленный validator успешно прошёл в GitHub Actions run #25 (ID `47519656476`) на commit `68602b7072aead82ee2fd1708cf0698ea493f27c`.
- В validation log присутствует `JARVIS_BLOCKOUT_VALIDATION_PASSED`; ошибок SyntaxError/traceback в шаге валидации нет.
- Проверено: 43 Blender meshes, 43 GLB meshes, 1 skin; actions `JARVIS_Greeting` и `JARVIS_Idle` присутствуют в .blend и GLB; в GLB 54 channels и 54 samplers на каждую из двух анимаций.
- GLB size: 1,992,172 bytes.
- Artifact ID `15931719742`; ZIP size 776,637 bytes; SHA-256 `8aa8ab7d6aff39d4ce404a84e46ef995a242242805deff2526d46cdd029573e8`; срок хранения до 2027-01-04 12:26:54 UTC.
- Архив артефакта скачан и локально проверен: SHA-256 совпал с digest GitHub; ZIP содержит .blend, .glb и оба Blender-лога.
- Независимая статическая проверка GLB подтвердила glTF 2.0, 62 nodes, 43 meshes, 1 skin с 18 joints, 6 materials, обе анимации; внешние image/texture assets в GLB отсутствуют.

### Godot smoke-test — подготовка
- Создан изолированный проект `godot-smoke/project.godot`, не затрагивающий основную сцену академии.
- Добавлен `godot-smoke/scripts/jarvis_smoke_test.gd`: после импорта GLB проверяет Skeleton3D, кости, MeshInstance3D, AnimationPlayer и запуск `JARVIS_Idle` / `JARVIS_Greeting`.
- Workflow расширен: скачивание официального Godot 4.7.2, проверка SHA-512 по официальному `SHA512-SUMS.txt`, headless import и runtime smoke test.
- Первый запуск нового workflow завершился до создания job из-за ошибочно задублированного шага upload-artifact. Дубликат удалён в commit `27a8b0cae6b5762963a86ca1888011e40e84121d`.
- Следующий CI run должен подтвердить, что Godot 4.7.2 действительно импортирует GLB и запускает обе анимации. До появления успешного лога `JARVIS_GODOT_SMOKE_TEST_PASSED` импорт/runtime остаётся неподтверждённым.

### Не выполнено / не подтверждено
- Визуальная приёмка blockout против утверждённого concept sheet.
- High-poly/production модель, качественная топология, финальные PBR-текстуры и production skinning.
- Проверка деформаций суставов, shape keys/мимики и дополнительных жестов.
- Успешный импорт GLB и проигрывание Idle/Greeting в Godot 4.7.2.
- Android-профилирование и тестирование на физическом целевом устройстве.
- Текущий blockout нельзя называть финальной 3D-моделью или готовым персонажем.

### Следующие обязательные шаги
1. Получить новый CI run после исправления workflow и прочитать import/runtime logs.
2. Если smoke test падает — исправить точную причину и повторить; не ослаблять проверки ради зелёного статуса.
3. После успешного импорта сделать визуальную проверку против утверждённого concept sheet.
4. Улучшать лицо, броню, PBR, риг и деформации без изменения канона.
5. Зафиксировать результаты в handoff и PR #2. PR остаётся open + draft; не сливать без прямого разрешения.


## Операционный статус запуска Godot CI

- Дублированный upload-artifact step удалён: commit `27a8b0cae6b5762963a86ca1888011e40e84121d`.
- Smoke-test script учитывает возможный префикс AnimationLibrary в именах импортированных анимаций: commit `60cfdb17942d07ffdb5b2786bf656ee79dfdece3`.
- Ручной dispatch через GitHub Actions UI не выполнен: GitHub потребовал вход, но форма авторизации истекла. CI run не создан.
- Пока нет лога Godot import/runtime, успешность импорта GLB и воспроизведения анимаций не подтверждена.
- Для продолжения требуется авторизованный запуск workflow в GitHub Actions на ветке `feat/jarvis-3d-blockout-pipeline`; критерий успеха — явный `JARVIS_GODOT_SMOKE_TEST_PASSED`.


## Результат Godot smoke-test — 2026-12-05

- Run #40: https://github.com/autolinekazahstan-debug/JARVIS-KZ-Technology-Academy/actions/runs/47521739984 — success.
- Godot 4.7.2 импортировал GLB; runtime smoke-test завершился маркером `JARVIS_GODOT_SMOKE_TEST_PASSED`.
- Подтверждено: 1 Skeleton3D, 18 bones, 43 MeshInstance3D, 1 AnimationPlayer, actions `JARVIS_Greeting` и `JARVIS_Idle`.
- Blender validation тоже прошла: `JARVIS_BLOCKOUT_VALIDATION_PASSED`.
- Artifact ID `15933741886`; ZIP SHA-256 `5c70a21b051b4c87510c56d00d94ee1a02b6d6a84586604e6f5c0dd56cc26daf`; срок хранения до 2027-01-04 12:50:30 UTC. Архив скачан и hash сверён с GitHub digest.
- Доказан только структурный импорт и запуск анимаций в Godot. Визуальная приёмка против концепта, production skinning, мимика, Android performance и APK всё ещё не подтверждены.
- Следующий этап: визуальная приёмка, затем улучшение модели и отдельная проверка материалов/деформаций без изменения канона.


## Визуальная проверка и следующий проход — 2026-12-05

### Run #49 — подтверждённый рендер и Godot
- Run #49: https://github.com/autolinekazahstan-debug/JARVIS-KZ-Technology-Academy/actions/runs/47522160415 — success.
- Исправлена зависимость headless Blender от EGL/OpenGL: workflow устанавливает runtime-библиотеки до рендера.
- Созданы и включены в artifact два изображения: `previews/jarvis-front.png` и `previews/jarvis-three-quarter.png`.
- Artifact ID: `15933368379`; SHA-256 ZIP: `9303d9c838d39d2a37ad8bea6a4061d183831f6bf5e6dd73d076d6ee318f38e7`; размер 3,017,982 bytes; срок хранения до 2027-01-04.
- ZIP скачан; локальный SHA-256 совпал с GitHub digest. Внутри подтверждены оба PNG, .blend, .glb и логи.
- Рендеры визуально просмотрены. Текущая геометрия явно остаётся простым блочным роботом: схематичное лицо, жёсткий прямоугольный торс, шарообразные плечи и примитивные конечности. Это не проходит визуальную приёмку и не считается похожей на утверждённый образ production-моделью.
- В логах рендера есть EGL_BAD_MATCH warning, однако оба PNG успешно сохранены и присутствует `JARVIS_PREVIEW_RENDERING_PASSED`. Godot завершился `JARVIS_GODOT_SMOKE_TEST_PASSED`: 18 bones, 43 mesh instances, 2 animations.

### Следующий проход геометрии
- Commit `0bb1aa1c13bd7feb4f1cd0c2ac2835c720d34ab8`: повышена детализация/сглаживание сферических элементов, уточнены лицо, челюсть, волосы, глаза, грудные и плечевые бронепанели, добавлены циановые трассеры.
- Commit `bf9c40d0cb62140961c30d2cd9c49a5a5adde561`: validator теперь проверяет шесть обязательных материалов, назначение материалов всем mesh parts и наличие материалов в GLB.
- CI run #51 на commit генератора завершился failure до генерации модели: официальный сервер Blender вернул HTTP 403 при скачивании архива. Это внешний download failure, не результат теста нового генератора.
- Workflow обновлён: curl повторяет также transient HTTP errors с увеличенным числом попыток (commit `9e920f080f0a50593c0952846666daf180815f55`). Следующий запуск должен проверить полный новый набор изменений.
- Не считать улучшенную геометрию принятой до нового успешного CI и визуального осмотра PNG.

### Критерий следующей визуальной итерации
- Перейти от простых примитивов к более анатомически убедительной форме головы и лица, выразительным волосам, сегментированному экзокостюму, механическим сочленениям и деталям спины.
- Не менять утверждённые пропорции/силуэт и палитру; дополнительные детали должны опираться на основной концепт и turnaround-лист.
- Сохранять прежний успешный run #49 как baseline, а каждый новый рендер сравнивать с ним и утверждёнными референсами.


### Download mirror and CI deduplication
- Run #59: https://github.com/autolinekazahstan-debug/JARVIS-KZ-Technology-Academy/actions/runs/47522777296 — failure до генерации: официальный download endpoint вернул HTTP 403 на всех 5 попытках. Новый generator/material validator не проверен этим запуском.
- Проверен каталог официального Blender Download Mirror Service: `mirror.blender.org/release/Blender4.2/`; в нём присутствует Blender 4.2.23 Linux x64 и официальный SHA-256 sidecar. Это официальный сервис зеркалирования Blender, а не случайный сторонний архив. Источник: https://mirror.blender.org/release/Blender4.2/
- Workflow переключён на `https://mirror.blender.org/release/Blender4.2`, SHA-256 verification сохранена.
- Чтобы не запускать две дорогие сборки на каждый push в PR-ветке, push trigger удалён; остаются pull_request и workflow_dispatch. Обновления открытого PR продолжают запускать CI автоматически.
- Workflow changes commit: `6da62525296e57b150066e16610c4bdca8fcb816` (official mirror), затем `1cf44ab911910457c52a068d95970a2a1d258b15` (deduplicate triggers).
- Run #63 на новой схеме и официальном mirror: https://github.com/autolinekazahstan-debug/JARVIS-KZ-Technology-Academy/actions/runs/47522867886 — ожидает полного завершения.


## Facial expression morph-target foundation — 2026-12-05

### Implemented in the current PR branch
- The editable Blender blockout now defines face morph targets: `FaceSmile` and `FaceJawOpen`.
- The mouth mesh now defines `MouthOpen` and `MouthSmile`.
- Blender validation checks the source shape keys and verifies that at least four morph targets are exported in the GLB.
- The isolated Godot 4.7.2 smoke test checks that all four named morph targets survive import.

### Verification boundary
- Code changes are committed, but the new Blender/GLB/Godot checks are **pending CI** until a new successful Actions run reports all validation markers.
- These are foundational deformation controls, not a finished facial rig. They are not yet driven by voice/lip-sync, and facial animation clips are not yet authored.
- Do not claim lip-sync, blinking, realistic facial expression, or production-quality face deformation from these shape keys alone.
- Preserve the approved human-face + robotic-suit concept. The morph targets are subtle controls and do not authorize changing the character's appearance.

### Next gated steps
1. Run the Blender + Godot validation workflow and inspect the logs for shape-key export/import failures.
2. Inspect the newly rendered previews against the approved concept sheet before accepting any visual changes.
3. If imported targets pass, add animation curves for neutral-to-smile and mouth-open test clips, then validate playback in Godot.
4. Only after those tests, plan viseme mapping and connect it to the selected Russian voice pipeline.


## Handoff ledger — 2026-12-05 (single source of truth)

This section is the current handoff checkpoint. Read it before doing more work. Do not recreate completed steps or repeat the same investigations unless new evidence invalidates them.

### Repository / workflow state
- Repository: `autolinekazahstan-debug/JARVIS-KZ-Technology-Academy`.
- Active PR: [#2 — 3D blockout pipeline](https://github.com/autolinekazahstan-debug/JARVIS-KZ-Technology-Academy/pull/2).
- Active branch: `feat/jarvis-3d-blockout-pipeline`; base branch remains unchanged.
- PR is open and unmerged. Do not merge, close, or change repository visibility without explicit user approval.
- CI workflow is intentionally triggered by PR updates and manual dispatch; duplicate push trigger was removed to avoid duplicate expensive builds.
- Blender source is generated using official Blender 4.2.23 LTS from the official Blender mirror with SHA-256 verification. Godot CI uses official Godot 4.7.2 with SHA-512 verification.

### Completed and verified baseline (do not repeat)
- Editable Blender scene and GLB generation.
- Provisional 18-bone armature; 43+ separate mesh objects; six assigned PBR material families.
- `JARVIS_Idle` and `JARVIS_Greeting` actions exported.
- Successful baseline Godot 4.7.2 import/runtime test in run #40: 18 bones, 43 MeshInstance3D nodes, AnimationPlayer, both animations start; marker `JARVIS_GODOT_SMOKE_TEST_PASSED`.
- Successful five-view preview render in run #49: front, three-quarter, profile, back, back-three-quarter. Marker `JARVIS_PREVIEW_RENDERING_PASSED`.
- The baseline blockout was visually inspected and rejected as final art: it remains visibly primitive/blocky and does not yet meet the approved concept. Keep this limitation explicit.
- Earlier CI failures caused by official Blender download HTTP 403 and duplicate workflow steps were diagnosed; official mirror and workflow trigger deduplication are already in place. Do not repeat those fixes without new evidence.

### Facial morph target work (source committed, verification status below)
- Blender generator defines `FaceSmile`, `FaceJawOpen` on Human face and `MouthOpen`, `MouthSmile` on Mouth.
- Blender validator checks source shape keys and exported GLB targets. The latest Blender validation in run #47523987207 passed and logged all four target names plus `JARVIS_BLOCKOUT_VALIDATION_PASSED`.
- Godot smoke test was extended to assert all four morph targets survive import. First attempt failed due to a literal escaped newline in GDScript line 84, not due to missing morph targets.
- That syntax error was corrected in commit `a22e72e6daa914c3571947315ccfa6011c46312d`. A new PR CI run must confirm the corrected script and morph-target import; until then Godot morph import is pending, not passed.

### Known verification boundaries
- The current model is still a procedural blockout, not a final high-detail production character.
- Shape keys are foundational deformation controls, not a finished facial rig. No proven lip-sync, viseme animation, blinking, eye tracking, or voice-driven facial movement yet.
- No Android device performance test or APK acceptance has been completed by this 3D pipeline.
- The current visual preview must not be represented as a final character matching the approved concept.

### Next actions (continue here, do not restart)
1. Inspect the newest CI run for commit `a22e72e6...`; verify Blender morph-target validator and Godot smoke-test markers. If it fails, inspect the exact failing log and fix only the cause.
2. Download/inspect the new five-view previews only after a successful workflow; compare against `assets/character/jarvis-approved-concept.webp` and the visual reference documents.
3. Replace the procedural blockout progressively with a more convincing anatomical face, hair, segmented exosuit, joints, and production materials while preserving the approved design. Do not merely add more primitive shapes and call it finished.
4. Once facial deformation is visually checked, add expression animation clips (neutral, smile, jaw/mouth open) and test playback in Blender and Godot.
5. Only after expression playback is verified, plan Russian speech visemes and connect them to the selected TTS/voice pipeline.
6. Keep PR #2 open/unmerged. Update this ledger after each verified milestone and before handing off.

### Work discipline
- Always read this ledger and inspect current PR head/CI before writing code.
- Reuse successful run #40 and #49 as baseline evidence; do not repeat their setup/render work unless code changes require a fresh build.
- Do not report pending work as complete. No invented APK/artifact links or success claims.
- Preserve repository privacy, use free/official tooling where possible, and do not run untrusted external code.

## Facial animation export debugging — 2026-12-05

- CI run #75 (47525127992, commit ebd7f316) generated the Blender scene/GLB successfully but failed validation: GLB omitted JARVIS_Expression_Neutral and JARVIS_Expression_Smile; later preview/Godot steps were skipped. This is an export failure, not a Godot failure.
- Root cause: one Blender Action was repeatedly assigned to two independent shape-key datablocks (face and mouth). Each later assignment replaced the earlier active Action, so the exporter could not emit the intended combined clips. Constant neutral curves were also vulnerable to glTF optimization.
- Corrective implementation: separate named actions per independent shape-key datablock. Six clips cover face/mouth neutral, smile, and speech-open: JARVIS_Face_Neutral, JARVIS_Face_Smile, JARVIS_Face_SpeechOpen, JARVIS_Mouth_Neutral, JARVIS_Mouth_Smile, JARVIS_Mouth_SpeechOpen. Neutral uses an almost imperceptible keyed pulse so a real morph-weight channel survives export.
- Blender validator and Godot smoke test now require all six clips and verify morph-weight channels in GLB.
- Fix commits: generator 137aa1ae21ada9e1092f8f9751fed291101eec21; validator b56ea148d7c1991b87645b665af78040a2f65568; Godot smoke test 8d40af237c4cdb7a5cd309fc117af666f69b62d0.
- Verification status: run #76 started on intermediate generator commit 137aa1a and does not include the final validator/Godot updates. Wait for CI with head SHA 8d40af237c4cdb7a5cd309fc117af666f69b62d0 before calling this fixed.

## Facial animation export correction — 2026-12-05 (NLA association)

- The two CI runs on commits `8d40af2` and `40a75e3` both generated the GLB but failed the Blender validator because four shape-key clips were absent: face/mouth Neutral and Smile. SpeechOpen clips were present.
- Root cause: Blender glTF `ACTIONS` mode exports actions associated with objects as active actions or stashed NLA tracks. Shape-key animation lives on the mesh `Key` datablock; assigning its active Action alone did not register the clip for export.
- Generator correction in commit `0248ca515000e3f130861106c994ca24077d4654`: every face/mouth shape-key action is now stashed on its own named NLA track and the active action slot is cleared after stashing. The intended six clip names are preserved.
- Validator correction in commit `6bfe7e87038f428884df989ab3bd300b9eabbc51`: explicitly checks all three face NLA tracks and all three mouth NLA tracks exist before checking exported GLB animations and morph-weight channels.
- Official Blender glTF documentation confirms that Actions mode exports active actions and NLA-stashed actions; this explains the missing clips and motivates the fix.
- CI run `47525672843` tests the generator commit `0248ca5` and is currently in progress. It predates the validator hardening commit, so it is a useful exporter check but not the final full-head verification.
- Current PR head at handoff: `6bfe7e87038f428884df989ab3bd300b9eabbc51`. A fresh CI run for this exact head is required before accepting the fix.
- Do not claim facial animation export or Godot playback passed until the exact-head run reports Blender validation, preview rendering, and Godot smoke-test success markers.


## First full successful facial export + Godot import — 2026-12-05

- Exact-head CI run `47525711913` on `b90872ad737bdc0fc9cc3818ddf87a4645a06d08` completed successfully. Blender generated and validated the scene/GLB; all eight animation clips and four morph targets were present; all five preview views rendered; Godot 4.7.2 imported the GLB and found 18 bones, 64 MeshInstance3D nodes, one AnimationPlayer, all eight clips and all four morph targets.
- Artifact `jarvis-blender-blockout` (ID `15934684697`) was downloaded and inspected. It contains the editable .blend, 3.36 MB GLB, logs and five PNG views. The current character is still a stylized primitive blockout with a simple face and segmented placeholder armor. It is NOT visually approved or production-ready and must not replace the approved concept.
- Further verification improvement in commit `929a84839950c1a073debad969125d45d2752e2b`: Godot smoke test now seeks to the middle of each Smile and SpeechOpen clip and checks the corresponding imported blend-shape weight exceeds 0.4. This verifies actual morph playback, not just clip presence or AnimationPlayer.is_playing().
- Required next step: run CI on the exact current head and confirm the four runtime deformation checks. If successful, begin a controlled anatomical refinement pass (face proportions/eyes/nose/mouth, hair silhouette, articulated armor panels/joints) while preserving the approved concept and retaining the editable rig. Visual acceptance requires fresh rendered views and human comparison against the approved concept.


## Controlled facial silhouette and exosuit refinement — 2026-12-05

- Verified CI run `47544437536` on code commit `929a84839950c1a073debad969125d45d2752e2b` completed successfully. Godot runtime explicitly verified four animated morph weights: FaceSmile 0.80, FaceJawOpen 0.85, MouthSmile 0.75, MouthOpen 1.00. Five preview renders completed and artifact `15942947030` was uploaded.
- New modeling pass committed as `3e69bde15df205cc117cb5d2adba9e7f6cdd9a08`: gently tapered human-face base silhouette, cheek contours, refined jaw/chin, layered hair silhouette, nose/lip details, clavicle/rib/neck armor segmentation, forearm cuffs, and knee light details. Existing armature, morph names, animation tracks and approved concept asset are preserved.
- This pass is **pending CI and visual inspection**. Do not call the character visually approved or production-ready until the new five-view artifact is downloaded and compared against the approved concept. The current pass intentionally remains an editable procedural refinement, not a replacement concept.
- Next gate: verify the CI run triggered by commit `3e69bde`; inspect Blender validation, all five preview renders, GLB animation/morph channels, and Godot facial playback. If green, inspect the five views before deciding whether to refine topology/materials further.


### 6. Двусторонняя проверка суставов (этап начат)
- После успешного Godot smoke run `47545874743` подтверждены реальные повороты `forearm.L` (0.956 rad) и `shin.L` (0.483 rad), а также четыре facial morph playback.
- Artifact `15944215281` содержит 93 mesh parts, 18 костей, 10 actions и пять preview renders.
- Следующая итерация добавляет 12 регрессионных клипов: плечо, локоть, запястье, бедро, колено и голеностоп слева и справа. Godot обязан проверять фактический угол каждой кости, а Blender validator — наличие всех bilateral bones/actions.
- Это проверка вращения костей, не финальное подтверждение skin deformation или качества геометрии в крайних позах. После CI нужен осмотр pose renders и переход к непрерывному skinning для гибких частей.
