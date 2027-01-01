# =============================================================================
# HYDRA-UMC-EDITOR-STL - tests: typed numbers, whole files, safe names and safe hand-over
# Copyright (C) 2026 JuanenRac (Electro Hobby 3D) <electrohobby3d@gmail.com>
# GPL-3.0-or-later - see LICENSE
# =============================================================================
from __future__ import annotations

import xml.etree.ElementTree as ET
from pathlib import Path

import numpy as np
import pytest
from stl import mesh as stl_mesh

from hydra_umc_editor_stl import i18n, settings, urdf_bridge
from hydra_umc_editor_stl.catalog_push import CatalogPushError, ServerClient, build_assembly_urdf, push_warnings
from hydra_umc_editor_stl.model_catalog import load_model
from hydra_umc_editor_stl.stl_ops import (
    StlOpsError,
    list_trash,
    remove_part,
    restore_from_trash,
    revert_part,
    transform_part,
)
from hydra_umc_editor_stl.typed_number import parse_number

PACKAGE = Path(i18n.__file__).parent


@pytest.fixture(autouse=True)
def _own_settings(tmp_path: Path, monkeypatch: pytest.MonkeyPatch) -> None:
    monkeypatch.setattr(settings, "SETTINGS_PATH", tmp_path / "settings.json")
    monkeypatch.setattr(settings, "save_lang", lambda lang: None)


def _model(ecosystem_root: Path):
    model = load_model(ecosystem_root, "studio", "robots-6-dof", "ar3")
    assert model is not None
    return model


def _width(path: Path) -> float:
    points = stl_mesh.Mesh.from_file(str(path)).vectors.reshape(-1, 3)
    return float(points[:, 0].max() - points[:, 0].min())


def _solid(name: str, x: float) -> str:
    return (
        f"solid {name}\n facet normal 0 0 1\n  outer loop\n   vertex {x} 0 0\n   vertex {x + 1} 0 0\n"
        f"   vertex {x} 1 0\n  endloop\n endfacet\nendsolid {name}\n"
    )


# --- decimal comma ---------------------------------------------------------------------------------------------

@pytest.mark.parametrize(("text", "number"), [("25,4", 25.4), ("0,5", 0.5), ("-1.5", -1.5), (" 3 ", 3.0), (",5", 0.5), ("1e-7", 1e-7)])
def test_a_decimal_comma_or_point_is_read_whole(text: str, number: float) -> None:
    assert parse_number(text, 9.0) == pytest.approx(number)


@pytest.mark.parametrize("text", ["abc", "25,4mm", "1.234,5", "1,2,3", "nan", "inf", "1e999", "--1"])
def test_what_is_not_a_number_is_refused(text: str) -> None:
    assert parse_number(text, 9.0) is None


def test_a_blank_field_keeps_its_default() -> None:
    assert parse_number("  ", 1.0) == 1.0


def _bridge(ecosystem_root: Path):
    pytest.importorskip("PySide6")
    from hydra_umc_editor_stl.qt_gui import EditorBridge

    bridge = EditorBridge(ecosystem_root)
    bridge.selectLibrary("studio")
    bridge.selectCategory("robots-6-dof")
    bridge.selectModel("ar3")
    bridge.selectPart("link_1.STL")
    return bridge


def test_the_window_scales_by_a_comma_number_and_keeps_the_selection_and_message(qt_app, ecosystem_root: Path) -> None:
    bridge = _bridge(ecosystem_root)
    part = _model(ecosystem_root).path / "link_1.STL"
    assert bridge.applyTransformText("0", "0", "0", "0", "0", "0", "0,5", "file") is True
    assert _width(part) == pytest.approx(5.0)
    assert bridge.selectedPart == "link_1.STL"
    assert bridge.statusText.startswith(i18n.t(bridge.language, "msg_transform_applied", min="", max="").split()[0])
    assert "5" in bridge.statusText


def test_one_field_that_is_not_a_number_changes_nothing(qt_app, ecosystem_root: Path) -> None:
    bridge = _bridge(ecosystem_root)
    part = _model(ecosystem_root).path / "link_1.STL"
    before = part.read_bytes()
    assert bridge.applyTransformText("5", "ten", "0", "0", "0", "0", "1", "file") is False
    assert part.read_bytes() == before
    assert bridge.statusText == i18n.t(bridge.language, "msg_invalid_number", value="ten")


def test_the_message_of_a_removal_and_of_a_restore_stays(qt_app, ecosystem_root: Path) -> None:
    bridge = _bridge(ecosystem_root)
    bridge.removeSelectedPart()
    assert bridge.statusText == i18n.t(bridge.language, "msg_remove_done", name="link_1.STL")
    bridge.restoreTrashEntry(bridge.trashEntries()[0]["entry"])
    assert bridge.statusText == i18n.t(bridge.language, "msg_restore_done", name="link_1.STL")


def test_the_fields_are_read_as_typed_the_drag_is_in_file_units_and_they_are_cleared() -> None:
    qml = (PACKAGE / "qml" / "Main.qml").read_text(encoding="utf-8")
    assert "parseFloat(" not in qml
    assert 'rxField.text, ryField.text, rzField.text, scaleField.text, "file")' in qml
    assert "function resetTransformFields()" in qml
    assert "window.resetTransformFields()" in qml


# --- several solids in one text file ---------------------------------------------------------------------------

def test_every_solid_of_a_text_file_survives_a_transform(tmp_path: Path) -> None:
    (tmp_path / "two.stl").write_text(_solid("a", 0) + _solid("b", 10) + "\n", encoding="ascii")
    box = transform_part(tmp_path, "two.stl", translate=(0.0, 0.0, 1.0))
    assert box.max_xyz[0] == pytest.approx(11.0)
    assert len(stl_mesh.Mesh.from_file(str(tmp_path / "two.stl")).vectors) == 2


# --- names in the trash ----------------------------------------------------------------------------------------

@pytest.mark.parametrize("name", ["base__v2.stl", "parts/nozzle__a.stl", "parts/x%2Fy.stl"])
def test_a_removed_part_comes_back_under_its_own_name(ecosystem_root: Path, name: str) -> None:
    model = _model(ecosystem_root).path
    target = model / name
    target.parent.mkdir(exist_ok=True)
    target.write_bytes((model / "link_1.STL").read_bytes())
    remove_part(model, name)
    assert list_trash(model)[0]["original"] == name
    assert restore_from_trash(model, list_trash(model)[0]["entry"]) == name


def test_an_entry_written_before_is_read_by_the_folders_that_exist(ecosystem_root: Path) -> None:
    model = _model(ecosystem_root).path
    (model / "parts").mkdir()
    trash = model / ".trash"
    trash.mkdir()
    (trash / "20260101T000000000000Z_parts__a.stl").write_bytes(b"x")
    (trash / "20260101T000000000001Z_base__v2.stl").write_bytes(b"x")
    assert {entry["original"] for entry in list_trash(model)} == {"parts/a.stl", "base__v2.stl"}


# --- back to the previous version ------------------------------------------------------------------------------

def test_revert_swaps_the_part_with_its_previous_version(ecosystem_root: Path) -> None:
    model = _model(ecosystem_root).path
    part = model / "link_1.STL"
    transform_part(model, "link_1.STL", scale=2.0)
    revert_part(model, "link_1.STL")
    assert _width(part) == pytest.approx(10.0)
    revert_part(model, "link_1.STL")
    assert _width(part) == pytest.approx(20.0)


def test_revert_without_an_earlier_version_says_so(ecosystem_root: Path) -> None:
    with pytest.raises(StlOpsError, match="no earlier version"):
        revert_part(_model(ecosystem_root).path, "link_1.STL")


# --- the URDF --------------------------------------------------------------------------------------------------

def test_millimeter_meshes_carry_their_scale_and_meter_ones_do_not(ecosystem_root: Path) -> None:
    model = _model(ecosystem_root)
    scales = [mesh.get("scale") for mesh in ET.fromstring(build_assembly_urdf(model)).iter("mesh")]
    assert scales and set(scales) == {"0.001 0.001 0.001"}
    (model.path / "metadata.json").write_text('{"unit": "m"}', encoding="utf-8")
    meters = _model(ecosystem_root)
    assert {mesh.get("scale") for mesh in ET.fromstring(build_assembly_urdf(meters)).iter("mesh")} == {None}


# --- push warnings and partial placement -----------------------------------------------------------------------

def test_a_partly_placed_machine_is_not_pushed_unless_forced(ecosystem_root: Path, monkeypatch: pytest.MonkeyPatch) -> None:
    from hydra_umc_editor_stl import catalog_push

    model = _model(ecosystem_root)
    placement = catalog_push.PartPlacement((0.0, 0.0, 0.0), (1.0, 0.0, 0.0, 0.0))
    monkeypatch.setattr(catalog_push, "home_placements", lambda model, root: {"base_link.STL": placement})
    client = ServerClient("localhost", 1)
    client.token, client.role = "t", "admin"
    sent: list[str] = []
    monkeypatch.setattr(client, "_request", lambda method, path, body=None, auth=False: sent.append(path) or {"slug": "s"})
    with pytest.raises(CatalogPushError, match="stacked at the origin"):
        client.push_model(model, "robots-6-dof", confirmed=True)
    assert sent == []
    assert client.push_model(model, "robots-6-dof", confirmed=True, allow_stacked=True) == "s"


def test_the_window_shows_the_warnings_in_its_language(qt_app, ecosystem_root: Path) -> None:
    bridge = _bridge(ecosystem_root)
    text = bridge.pushWarnings("robots-6-dof")
    assert text.startswith(i18n.t(bridge.language, "push_warnings_title"))
    assert i18n.t(bridge.language, "push_warn_unplaced", count=2, example="base_link.STL") in text
    assert push_warnings(_model(ecosystem_root), "robots-6-dof", ecosystem_root)[0].startswith("Parts of a robot")
    qml = (PACKAGE / "qml" / "Main.qml").read_text(encoding="utf-8")
    assert "onOpened: pushWarningsLabel.text = backend.pushWarnings(" in qml


# --- the hand-over to the URDF editor --------------------------------------------------------------------------

def test_work_done_in_an_earlier_hand_over_is_kept(tmp_path: Path, ecosystem_root: Path) -> None:
    model = _model(ecosystem_root)
    first = urdf_bridge.prepare_model_for_urdf_editor(model, ecosystem_root, tmp_path / "out")
    (first.parent / "edited.urdf").write_text("work", encoding="utf-8")
    urdf_bridge.prepare_model_for_urdf_editor(model, ecosystem_root, tmp_path / "out")
    kept = list((tmp_path / "out").glob("*/edited.urdf"))
    assert [path.read_text(encoding="utf-8") for path in kept] == ["work"]
    assert kept[0].parent != first.parent


def test_the_editor_runs_with_its_own_python(tmp_path: Path) -> None:
    python = tmp_path / ".venv" / "Scripts" / "python.exe"
    python.parent.mkdir(parents=True)
    python.write_bytes(b"")
    assert urdf_bridge._editor_python(tmp_path / "main.py") == str(python)


def test_an_editor_that_dies_at_once_is_not_reported_as_opened(tmp_path: Path) -> None:
    editor = tmp_path / "main.py"
    editor.write_text("raise SystemExit(3)\n", encoding="utf-8")
    with pytest.raises(urdf_bridge.UrdfBridgeError, match="exit code 3"):
        urdf_bridge.launch_urdf_editor(editor, tmp_path / "m.urdf")


def test_the_new_command_swaps_versions(ecosystem_root: Path) -> None:
    from hydra_umc_editor_stl.main import build_parser

    transform_part(_model(ecosystem_root).path, "link_1.STL", scale=2.0)
    args = build_parser().parse_args(["revert", "--root", str(ecosystem_root), "studio", "robots-6-dof", "ar3", "link_1.STL"])
    assert args.func(args) == 0
    assert _width(_model(ecosystem_root).path / "link_1.STL") == pytest.approx(10.0)
    assert np.isfinite(_width(_model(ecosystem_root).path / "link_1.STL"))
