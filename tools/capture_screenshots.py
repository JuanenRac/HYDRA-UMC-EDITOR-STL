# =============================================================================
# HYDRA-UMC-EDITOR-STL - tools/capture_screenshots.py
# Copyright (C) 2026 JuanenRac (Electro Hobby 3D) <electrohobby3d@gmail.com>
# GPL-3.0-or-later - see LICENSE
#
# Takes the screenshots of the README: the real Qt Quick window, placed far outside the desktop without taking the focus (the 3D view needs the graphics
# card, which the offscreen Qt platform does not give), with the public model library that HYDRA-UMC-STUDIO ships (given with --models). No settings of the user are read or written and nothing is sent to any network.
#
#   python tools/capture_screenshots.py --models ../HYDRA-UMC-STUDIO/public/models [--out DIR]
#
# It takes no mouse or keyboard of the desktop. Run it from the repository root, with an interpreter that has PySide6 and numpy-stl.
# =============================================================================
from __future__ import annotations

import argparse
import os
import sys
import tempfile
import time
from pathlib import Path

if sys.platform == "win32":
    os.environ.setdefault("QT_SCALE_FACTOR", "1")
HERE = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(HERE / "src"))

SCREENS = [
    ("robot-arm", "studio", "robots-6-dof", "ar4"),
    ("machine", "studio", "machine-pnp", None),
    ("heated-beds", "studio", "heatedbeds", None),
]


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--models", required=True, help="a model library folder (category/model/files)")
    parser.add_argument("--out", default=str(HERE / "images" / "screenshots"))
    args = parser.parse_args()
    out = Path(args.out)
    out.mkdir(parents=True, exist_ok=True)
    home = tempfile.mkdtemp(prefix="editor-stl-shots-")
    os.environ["USERPROFILE"] = os.environ["HOME"] = home   # the settings file of the program goes to a throw-away folder
    os.environ["HYDRA_UMC_LIBRARY_DIR"] = str(Path(args.models).resolve())

    from PySide6.QtCore import Property, QObject, Qt, QUrl
    from PySide6.QtGui import QGuiApplication, QWindow
    from PySide6.QtQml import QQmlApplicationEngine, qmlRegisterType
    from PySide6.QtQuickControls2 import QQuickStyle

    from hydra_umc_editor_stl import i18n, qt_gui
    from hydra_umc_editor_stl.stl_geometry import StlGeometry

    class Bench(qt_gui.EditorBridge):
        """The real bridge; only the folder shown on screen is a made-up one (the real one holds the name of the user)."""

        @Property(str, notify=qt_gui.EditorBridge.languageChanged)
        def ecosystemRoot(self) -> str:
            return "C:/hydra-bench/workspace"

    def settle(seconds: float = 1.5) -> None:
        end = time.time() + seconds
        while time.time() < end:
            app.processEvents()
            time.sleep(0.02)

    QQuickStyle.setStyle("Basic")
    app = QGuiApplication.instance() or QGuiApplication(sys.argv)
    i18n.resolve_initial_lang = lambda: "en"
    qmlRegisterType(StlGeometry, "HydraUmcEditorStl", 1, 0, "StlGeometry")
    engine = QQmlApplicationEngine()
    bridge = Bench(Path(home))
    engine.rootContext().setContextProperty("backend", bridge)
    engine.setInitialProperties({"visible": False, "visibility": QWindow.Visibility.Hidden})   # the window is shown below, off the desktop
    engine.load(QUrl.fromLocalFile(str(Path(qt_gui.__file__).with_name("qml") / "Main.qml")))
    if not engine.rootObjects():
        print("SCREENSHOTS=FAIL the interface did not load")
        return 1
    root = engine.rootObjects()[0]
    root.setFlags(Qt.WindowType.Tool | Qt.WindowType.FramelessWindowHint | Qt.WindowType.WindowDoesNotAcceptFocus)
    root.setPosition(-20000, -20000)   # never on the desktop
    root.setProperty("width", 1600)
    root.setProperty("height", 1000)
    root.show()
    def show_choice(*values: str) -> None:
        """A choice made from code does not move the combo boxes, so put them where a click would have left them."""
        lists = [list(bridge.libraries), list(bridge.categories), list(bridge.models)]
        for box in root.findChildren(QObject):
            if "Combo" not in box.metaObject().className():
                continue
            entries = box.property("model")
            entries = entries.toVariant() if hasattr(entries, "toVariant") else entries
            for options, value in zip(lists, values, strict=True):
                if isinstance(entries, list) and entries == options:
                    box.setProperty("currentIndex", options.index(value))

    for name, library, category, model in SCREENS:
        bridge.selectLibrary(library)
        bridge.selectCategory(category)
        chosen = model if model in bridge.models else (bridge.models[0] if bridge.models else None)
        if chosen is None:
            print("skipped", name)
            continue
        bridge.selectModel(chosen)
        if name == "robot-arm" and bridge.hasAssembly:
            bridge.setAssembledView(True)
        if name == "heated-beds" and bridge.parts:
            bridge.selectPart(bridge.parts[-1]["filename"])
        settle(1.0)
        show_choice(library, category, chosen)
        settle(2.5)
        print("assembly", bridge.hasAssembly, len(bridge.parts))
        image = root.grabWindow()
        path = out / f"{name}.png"
        image.save(str(path))
        print("wrote", path, image.width(), "x", image.height(), chosen)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
