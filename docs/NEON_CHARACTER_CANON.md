# NEON — канонический визуальный паспорт персонажа

**Статус: ЗАФИКСИРОВАНО. Не переосмысливать и не менять дизайн без прямого указания пользователя.**

Дата утверждения: 7 декабря 2026 года. Источник решения: четырёхракурсный референс NEON, загруженный пользователем в чат 7 декабря 2026 года. Этот референс является единственным главным визуальным источником истины для 3D-модели, анимаций, иконок персонажа, иллюстраций, экранов приветствия и будущих материалов академии.

## 0. Точный исходный референс

- Имя загруженного оригинала: `1796584398894.png`
- Размер: `1536 × 857 px`, RGB PNG.
- SHA-256 оригинала: `fa00da4746573359ce3c9b9099b2d7b8d59bc230a04639b1748085a225ea4a0a`
- Этот четырёхракурсный лист (FRONT / SIDE / BACK / 3/4 VIEW) является визуальным эталоном. Не заменять его текстовым пересказом или другой картинкой.
- **Хранение бинарника:** сам PNG пока не добавлен в Git-дерево. До его отдельной загрузки SHA-256 служит контрольным отпечатком именно этого пользовательского файла; это не означает, что бинарник уже доступен из репозитория.

## 1. Общий силуэт и пропорции

NEON — компактный дружелюбный парящий робот-компаньон с мягкой, гладкой, обтекаемой геометрией. Не гуманоид в броне, не игрушечный трансформер, не металлический андроид и не угловатый low-poly робот.

- Голова крупная, округлая, почти яйцевидная, шире шеи и заметно крупнее туловища по визуальной массе.
- Туловище компактное, гладкое, с широкими плечами и сужающейся вниз формой щита/капли.
- Руки две, узкие, отдельные от корпуса, расположены по бокам и свисают вниз. У рук должны быть видимые плечевые/локтевые сочленения, но они остаются визуально лёгкими.
- Ноги отсутствуют. Персонаж парит над опорной точкой/пьедесталом; не добавлять ноги, ступни, колёса или гусеницы.
- Корпус не должен выглядеть как набор отдельных цилиндров, коробок или примитивов. Переходы мягкие, поверхности непрерывные, края скруглённые.
- Сохранять читаемый фронтальный силуэт и сходство в боковом, заднем и 3/4 ракурсах.

## 2. Голова и лицо

- Основной материал головы — гладкая белая жемчужно-керамическая оболочка с мягким холодным отражением и умеренным глянцем.
- Лицевая панель — одна крупная чёрная овальная/скруглённо-прямоугольная стеклянная область на передней стороне головы. Она не должна превращаться в маленький экран или набор отдельных чёрных деталей.
- На панели ровно два выразительных ярко-голубых/циановых овальных глаза, симметричных по горизонтали. Глаза светятся, но не превращаются в два точечных светодиода.
- Никакого человеческого рта, носа, зубов, бровей, ресниц или реалистичной кожи.
- Голова полностью гладкая: без орнаментов, эмблем, цветных вставок и декоративных накладок.

## 3. Туловище и чистая поверхность

- Белая жемчужная керамика — доминирующий цвет корпуса.
- Грудь, спина, голова и боковые лепестки имеют гладкую непрерывную жемчужно-белую поверхность.
- Никаких орнаментов, медальонов, завитков, узоров, золотых/бирюзовых вставок, эмблем, наклеек или декоративных линий на роботе.
- Не добавлять маркировку или надпись на корпус. Фирменное имя NEON показывается только элементами интерфейса, если это требуется экраном.

## 4. Материалы и палитра

| Элемент | Обязательный вид |
|---|---|
| Основная оболочка | Белая жемчужно-керамическая, гладкая, мягкий глянец |
| Лицевая панель | Глубокое чёрное стекло, овальная |
| Глаза | Яркий электрический голубой/циан, мягкое свечение |
| Скрытые сочленения | Тёмный графит, виден только в зазорах |
| Подсветка парения | Сдержанный циановый акцент, не декоративная россыпь частиц |

Запрещены грязно-серый пластик вместо белой керамики, жёлтая/оранжевая оболочка, ржавчина, военная броня, чёрный металлический корпус, дешёвый пластиковый блеск и чрезмерный bloom.

## 5. Обязательные ракурсы и соответствие

Референс содержит четыре вида, и все четыре обязательны для проверки:

1. **Front:** крупная овальная голова, чёрная панель, два голубых глаза, полностью гладкая голова и чистый щитовой корпус, две тонкие боковые руки.
2. **Side:** выступающая округлая форма головы, лицевая панель видна сбоку, гладкая боковая поверхность головы и корпуса, глубина корпуса и отдельная рука.
3. **Back:** гладкая белая задняя часть головы и корпуса без декоративных элементов; видны обе руки.
4. **Three-quarter:** сохраняется узнаваемость головы, лица и пропорций, не теряется глубина головы и корпуса.

Перед визуальной приёмкой генерировать/рендерить минимум эти четыре ракурса в одном масштабе и сравнивать их с пользовательским изображением. Фронтальный вид в рабочем приложении должен оставаться главным.

## 6. Анимация и поведение

- Базовая поза: парит вертикально, фронтально обращён к пользователю, центрирован над пьедесталом.
- Не ходит, не бегает, не ездит и не покидает пьедестал.
- Камера не приближается к пользователю и не делает внезапный zoom.
- Idle: очень лёгкое плавное парение, спокойные глаза.
- Greeting: короткий дружелюбный жест правой рукой, небольшой наклон головы.
- Listening: едва заметный внимательный наклон головы; глаза остаются выразительными.
- Thinking: небольшой наклон головы и сдержанный жест рукой.
- Success: короткий позитивный жест обеими руками.
- Анимации не должны менять силуэт, растягивать корпус или вызывать пересечение деталей.
- Мимика выражается формой/яркостью глаз и движением головы, без добавления рта.

## 7. Жёсткие запреты

Не менять без прямого согласования:
- бело-жемчужную оболочку на иной цвет;
- чёрную овальную лицевую панель;
- два голубых овальных глаза;
- гладкую однотонную поверхность корпуса без орнаментов и декоративных вставок;
- крупную округлую голову и компактный щитовой корпус;
- две тонкие боковые руки;
- отсутствие ног;
- общий силуэт и пропорции четырёхракурсного референса.

Не использовать в качестве замены: RobotExpressive, жёлтого low-poly робота, Quaternius low-poly, случайные модели из генераторов, процедурного человечка, WALL-E-подобный корпус, мультяшный квадратный робот или generic humanoid.

## 8. Техническая реализация

- Основной движок: Godot 4.7.
- Моделирование и rigging: Blender, локальный Python build script.
- Формат поставки модели: glTF 2.0 binary (.glb).
- Rig: отдельные кости головы, корпуса, плеч, рук и кистей; геометрия привязана к костям.
- Обязательные клипы: Idle, Greeting, Listening, Thinking, Success.
- Материалы — PBR; оболочка робота однотонная жемчужно-белая, без декоративной геометрии или декалей.
- Не использовать обязательные облачные генераторы, платные кредиты, API keys, подписки или сетевые зависимости.
- Приоритет — визуальное качество и сходство с утверждённым референсом, а не минимальный размер APK.

## 9. Приёмка — без исключений

Модель не считается готовой только потому, что GLB экспортировался или CI прошёл.

Перед принятием должны быть выполнены все пункты:
- [ ] Четыре ракурса совпадают с каноническим образом.
- [ ] Силуэт и пропорции головы/корпуса/рук узнаваемы.
- [ ] Белая керамика, чёрное стекло и голубые глаза выглядят правильно.
- [ ] На голове, груди, спине и боковых лепестках нет орнаментов, цветных вставок или декоративных накладок.
- [ ] Скелет действительно управляет руками и головой.
- [ ] Все пять анимаций импортируются и проигрываются в Godot.
- [ ] В сцене нет дублирующегося робота, персонаж остаётся над пьедесталом.
- [ ] Проверены кадрирование, освещение, материалы и производительность в Android-сборке.

**Правило против повторных обсуждений:** этот документ является окончательной спецификацией внешности NEON. Не спрашивать пользователя заново о цвете, лице, пропорциях, ракурсах или общем стиле. Исполнитель должен реализовать зафиксированный образ и исправлять несоответствия самостоятельно. Изменения внешности допустимы только по новой прямой команде пользователя.

## 3D implementation refinement — 7 December 2026

The Blender source now builds the torso as a dedicated smooth tapered shield shell, rather than a single ellipsoid. The shell is a high-resolution lathed profile with a broad shoulder/chest section and a narrow rounded lower point, matching the supplied front silhouette more closely. The character uses a clean pearl-white ceramic shell, black visor, cyan eyes and articulated side appendages, with no decorative markings. This is a source-level geometry refinement; visual acceptance still depends on a successful Blender GLB export and inspection of the rendered preview.

## Temporary implementation mode — plain white pass (7 December 2026)

By explicit user instruction, all character ornaments and decorative markings are removed from the current repository implementation and visual specification. The robot remains plain pearl-white. Ornamentation is deferred and must not be reintroduced unless the user explicitly requests it later.

During this pass:
- Keep the approved rounded pearl-white head and smooth shield-shaped white torso silhouette.
- Keep the single large glossy black oval visor and exactly two bright cyan oval eyes.
- Keep the two slim articulated side arms and floating companion proportions; no legs, wheels, treads, or armor.
- Keep the face prepared for animation. Each eye exports independent morph targets named `Blink`, `Soft_Squint`, and `Bright_Wide` so later facial animation can control expression without rebuilding the mesh.
- Preserve head/arm rig and Idle, Greeting, Listening, Thinking, Success actions.
- No chest logo, no colored trim, no ornamental geometry or lettering. This is the current approved character design, not a temporary test-only appearance. Hidden mechanical joints and restrained cyan eye glow remain allowed.

The current Blender script implementation is a source change only. It is not visually accepted until the generated four-view preview is inspected and the GLB is verified in Godot.


## Floating petal appendages (current geometry correction)

The side appendages are **not humanoid arms**. NEON has two separate, floating, smooth white ceramic petals, one on each side of the torso, inspired by the detached levitating appendages of EVE. Keep a visible air gap between each petal and the torso. There must be no shoulder caps, upper-arm tubes, elbows, wrists, hands, fingers, or dark joint cuffs. The petals are compact, softly tapered leaf/teardrop forms with rounded volume and pointed ends; they hover beside the body and receive subtle independent motion through Petal.L and Petal.R rig controls. Preserve the large rounded head, black oval face panel, cyan eyes, compact shield torso, and the approved four-view proportions. The current approved design is plain pearl-white: no ornaments, colored trim or chest lettering. Ornamentation is deferred until an explicit future request.


## User-approved visual lock and navigation polish — 7 December 2026

The currently approved first NEON application visual is locked. Do not alter the character model, face, eyes, plain pearl-white materials, proportions, lighting, or the approved primary composition without a new explicit user request. Subsequent work may adjust only surrounding navigation elements and transitions.

- Academy topic spheres are reduced from 0.78 to 0.62 scale so they remain comfortably inside the viewport.
- Secondary thematic spheres are reduced slightly and their spacing tightened to avoid clipping at screen edges.
- Portal entry is refined as a continuous cinematic sequence: controlled aperture opening, closer camera approach, stronger depth expansion, and a gradual light-to-dark transition before revealing the destination.
- Welcome narration timing uses a shorter inter-phrase scheduling margin to reduce dead air. Do not speed up the voice itself or truncate spoken phrases.
- The NEON character's approved appearance remains frozen; any future visual work must be limited to the spheres, portal effects, and transition choreography.
