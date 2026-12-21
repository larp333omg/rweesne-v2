# RWEESNE v2

Модульная версия скрипта **RWEESNE v2.0** для ROB RUSH (Roblox / Luau).
Исходный монолитный файл разбит на **31 логический модуль**, а `build.py`
собирает их обратно в один исполняемый файл [`dist/rweesne-v2.lua`](dist/rweesne-v2.lua).

> **Важно.** Модули в `src/` — это не самостоятельные `require`-библиотеки, а части
> одного Luau-чанка. Они выполняются строго в порядке из `build.py`, поэтому
> `local`-переменные из ранних модулей (`State`, `Config`, `Util`, `UIRefs` и т. д.)
> доступны поздним. Запускать нужно собранный `dist/rweesne-v2.lua`, а не отдельные файлы.

## Возможности

- **Визуал:** Player ESP (бокс, заливка, здоровье, имена, дистанция, роль, glow,
  tracer, bullet trace), Cash ESP с иконкой банкноты и таймером респавна банка,
  Resource ESP, скин *Tung Tung Tung Sahur*, Wireframe / RGB Weapon Chams,
  Custom Sky и Custom Fog.
- **Аим:** Aimlock, Silent Aim, проверка видимости, выбор части тела и приоритета
  цели, предсказание, FOV-круг, индикатор дистанции, стили прицела.
- **Рейдж:** Spin, Anti-Aim, No Spread, No Recoil, Auto Fire, Rapid Fire,
  Trigger Bot, Speed, Auto Arrest, Auto Loot, Car Fly.
- **Камера:** Freecam и режим 4:3.
- **Интерфейс:** RU / EN, 5 тем (Violet, Dark, AMOLED, Glass, Midnight),
  поиск по функциям, конфиги с автосохранением, оповещения, индикатор активных
  функций, hit sound / hit effect, перетаскиваемое меню с пружинной анимацией.

## Структура

```text
rweesne-v2/
├── build.py                  # сборщик: src/ → dist/rweesne-v2.lua
├── main.lua                  # загрузчик для executor'а (HttpGet + loadstring)
├── dist/
│   └── rweesne-v2.lua        # готовый однофайловый бандл
├── src/
│   ├── core/                 # сервисы, состояние, конфиг, темы, локаль, утилиты, хранилище
│   ├── features/             # ESP, маркеры, аим, бой, камера, скин, чамсы, car fly и др.
│   ├── world/                # кастомное небо и туман
│   ├── ui/                   # фреймворк, меню, контролы, страницы, уведомления
│   └── app/                  # ввод, выгрузка, runtime-циклы, запуск
└── .github/workflows/build.yml
```

## Сборка

Нужен только Python 3.8+ (стандартная библиотека, без зависимостей).

```bash
python build.py            # собрать dist/rweesne-v2.lua
python build.py --check    # проверить, что dist актуален
```

## Использование

Репозиторий: https://github.com/larp333omg/MyPrivateee

1. **Через загрузчик** — запустите [`main.lua`](main.lua): он скачивает и выполняет
   `dist/rweesne-v2.lua` с raw-ссылки GitHub (нужны `HttpGet` и `loadstring`).
2. **Напрямую** — откройте `dist/rweesne-v2.lua` и вставьте его содержимое в executor
   (или соберите заново через `python build.py`).
3. Клавиша меню по умолчанию — **RightShift** (меняется в настройках).
4. Конфиги сохраняются через файловые функции executor'а:
   `rweesne_v2_autosave.txt`, `rweesne_v2_cfg_<имя>.txt`.

## Карта модулей

Номера строк указаны по исходному монолитному файлу — удобно сверять при правках.

| Модуль | Строки | Назначение |
| --- | ---: | --- |
| `core/00_prelude.lua` | 1–19 | Сервисы Roblox, `LocalPlayer`, `PlayerGui`. |
| `core/01_state.lua` | 20–50 | Общие таблицы (`State`, `Config`, `Themes`, `Locale`, `UIRefs`, `Util`) и список кастомных небес. |
| `core/02_config_defaults.lua` | 51–165 | Конфигурация по умолчанию (`defaultConfig`). |
| `core/03_themes.lua` | 166–190 | Палитры тем оформления. |
| `core/04_locale.lua` | 191–332 | Локализация RU/EN (`STRINGS`, `Locale.t`). |
| `core/05_utils.lua` | 333–643 | UI-хелперы, работа с текстом и числами, ключи, списки. |
| `core/06_storage.lua` | 644–890 | Схема конфигурации, сохранение/загрузка/удаление конфигов. |
| `features/07_esp.lua` | 891–1545 | Overlay-слои, классификация ролей, безопасные зоны, Player ESP. |
| `features/08_markers.lua` | 1546–2806 | Cash & Resource ESP: поиск, маркеры, таймер респавна банка. |
| `features/09_aim.lua` | 2807–3781 | Выбор цели, aimlock/silent aim, предсказание, FOV-круг, прицел, HUD. |
| `features/10_combat.lua` | 3782–4808 | Хуки silent aim, боевые циклы, движение и камера. |
| `features/11_freecam.lua` | 4809–4880 | Свободная камера (WASD, мышь, Space/Ctrl). |
| `features/12_aspect43.lua` | 4881–4921 | Режим соотношения сторон 4:3. |
| `features/13_hit_feedback.lua` | 4922–5180 | Звук и визуальный эффект попадания. |
| `features/14_skin.lua` | 5181–6464 | Скин *Tung Tung Tung Sahur* и процедурная анимация конечностей. |
| `features/15_weapon_chams.lua` | 6465–6956 | Wireframe / цветные чамсы оружия и RGB-подсветка. |
| `features/16_car_fly.lua` | 6957–7153 | Полёт на транспорте (Car Fly). |
| `features/17_interactions.lua` | 7154–7521 | Auto Arrest / Auto Loot: промпты, детекторы, взаимодействия. |
| `features/18_alerts.lua` | 7522–7558 | Оповещения о полиции и преступниках рядом. |
| `ui/19_framework.lua` | 7559–7705 | Базовый UI-фреймворк: слушатели, темы, локализация, `commitConfig`. |
| `world/20_custom_sky.lua` | 7706–7944 | Клиентское кастомное небо (обратимо). |
| `world/21_custom_fog.lua` | 7945–8120 | Клиентский кастомный туман через `Atmosphere` (обратимо). |
| `ui/22_sounds_notifications.lua` | 8121–8212 | Звуки, toast-уведомления, всплывающие карточки. |
| `ui/23_menu_shell.lua` | 8213–8425 | Геометрия окна, `refreshChrome`, переключение вкладок. |
| `ui/24_menu_build.lua` | 8426–9284 | Построение главного окна меню, таблица подписей полей. |
| `ui/25_controls.lua` | 9285–10035 | Фабрики контролов: тумблеры, слайдеры, выбор, цвет, клавиши, кастомное небо. |
| `ui/26_pages.lua` | 10036–10402 | Страницы вкладок, конфиги и выгрузка, поиск по функциям. |
| `app/27_input.lua` | 10403–10582 | Глобальный ввод: захват клавиш, drag, слайдеры, пружина окна. |
| `app/28_unload.lua` | 10583–10666 | Полная выгрузка скрипта (`State.Unload`). |
| `app/29_runtime.lua` | 10667–10774 | Привязка RenderStep/Heartbeat циклов, анимация нажатия кнопок. |
| `app/30_bootstrap.lua` | 10775–10816 | Инициализация интерфейса и запуск скрипта. |

## Разработка

- Редактируйте файлы в `src/`, **не** `dist/`, затем запускайте `python build.py`.
- В коммит попадают и исходники, и пересобранный `dist/rweesne-v2.lua`.
- Новый модуль: создайте файл в `src/`, добавьте путь в список `MODULES`
  в `build.py` (порядок = порядок исполнения) и пересоберите бандл.
- Логика скрипта при разбиении не менялась. Каждый модуль обёрнут в IIFE
  (`local Export1, Export2 = (function() ... return Export1, Export2 end)();`),
  чтобы не упереться в лимит Luau «200 локальных регистров» на главный чанк:
  наружу возвращаются только имена, которые используются в следующих модулях.
- Бандл проверен компилятором **Luau 0.751** (`luau-compile --binary`) — компилируется
  без ошибок. Если меняете модули, по возможности прогоняйте сборку через
  `luau-compile` или тестовый запуск в executor'е.
- CI (`.github/workflows/build.yml`) проверяет через `python build.py --check`,
  что `dist` синхронизирован с `src`.
