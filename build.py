#!/usr/bin/env python3
"""Сборщик RWEESNE v2.

Склеивает модули из src/ в один Luau-файл dist/rweesne-v2.lua.
Порядок модулей в MODULES — это порядок исполнения: модули являются
частями одного чанка и используют общие local-переменные из ранних файлов.

Использование:
    python build.py            # собрать dist/rweesne-v2.lua
    python build.py --check    # проверить, что dist актуален
"""

from __future__ import annotations

import argparse
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent
SRC = ROOT / "src"
DIST = ROOT / "dist" / "rweesne-v2.lua"

# Порядок исполнения модулей. Менять только вместе с зависимостями кода.
MODULES = [
    "core/00_prelude.lua",
    "core/01_state.lua",
    "core/02_config_defaults.lua",
    "core/03_themes.lua",
    "core/04_locale.lua",
    "core/05_utils.lua",
    "core/06_storage.lua",
    "features/07_esp.lua",
    "features/08_markers.lua",
    "features/08_cash_esp.lua",
    "features/09_aim.lua",
    "features/10_combat.lua",
    "features/11_freecam.lua",
    "features/12_aspect43.lua",
    "features/12_camera_fov.lua",
    "features/13_hit_feedback.lua",
    "features/14_skin.lua",
    "features/15_weapon_chams.lua",
    "features/16_car_fly.lua",
    "features/17_interactions.lua",
    "features/18_alerts.lua",
    "ui/19_framework.lua",
    "world/20_custom_sky.lua",
    "world/21_custom_fog.lua",
    "world/22_fullbright.lua",
    "ui/22_sounds_notifications.lua",
    "ui/23_menu_shell.lua",
    "ui/24_menu_build.lua",
    "ui/24_menu_snow.lua",
    "ui/25_controls.lua",
    "ui/26_pages.lua",
    "app/27_input.lua",
    "app/28_unload.lua",
    "app/29_runtime.lua",
    "app/30_bootstrap.lua",
]


def banner() -> str:
    module_list = "\n".join(f"--   {name}" for name in MODULES)
    return (
        "--[[\n"
        "    RWEESNE v2 — собранный однофайловый бандл.\n"
        "\n"
        "    ЭТОТ ФАЙЛ СГЕНЕРИРОВАН АВТОМАТИЧЕСКИ.\n"
        "    Редактируйте исходники в src/ и пересобирайте: python build.py\n"
        "\n"
        "    Порядок модулей:\n"
        f"{module_list}\n"
        "]]\n\n"
    )


def render_bundle() -> str:
    missing = [name for name in MODULES if not (SRC / name).is_file()]
    if missing:
        raise FileNotFoundError("Не найдены модули: " + ", ".join(missing))

    chunks = [banner()]
    for name in MODULES:
        text = (SRC / name).read_text(encoding="utf-8")
        text = text.replace("\r\n", "\n").replace("\r", "\n")
        if not text.endswith("\n"):
            text += "\n"
        chunks.append(text)
        chunks.append("\n")
    return "".join(chunks)


def main() -> int:
    parser = argparse.ArgumentParser(description="Сборка RWEESNE v2 в один Luau-файл")
    parser.add_argument(
        "--check",
        action="store_true",
        help="не записывать файл, а проверить что dist/rweesne-v2.lua совпадает со сборкой",
    )
    args = parser.parse_args()

    bundle = render_bundle()
    if args.check:
        if not DIST.is_file():
            print(f"FAIL: {DIST.relative_to(ROOT)} не существует — запустите python build.py")
            return 1
        current = DIST.read_text(encoding="utf-8")
        if current != bundle:
            print(f"FAIL: {DIST.relative_to(ROOT)} устарел — запустите python build.py")
            return 1
        print(f"OK: {DIST.relative_to(ROOT)} актуален ({len(MODULES)} модулей)")
        return 0

    DIST.parent.mkdir(parents=True, exist_ok=True)
    with DIST.open("w", encoding="utf-8", newline="\n") as fh:
        fh.write(bundle)

    lines = bundle.count("\n")
    size_kb = len(bundle.encode("utf-8")) / 1024
    print(f"Собрано: {DIST.relative_to(ROOT)}")
    print(f"Модулей: {len(MODULES)} | строк: {lines} | размер: {size_kb:.1f} КБ")
    return 0


if __name__ == "__main__":
    sys.exit(main())
