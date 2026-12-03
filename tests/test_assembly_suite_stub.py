# =============================================================================
# HYDRA-UMC-EDITOR-STL - tests/test_assembly_suite_stub.py
# Copyright (C) 2026 JuanenRac (Electro Hobby 3D) <electrohobby3d@gmail.com>
# GPL-3.0-or-later - see LICENSE
# =============================================================================
"""The assembled view against a stand-in for the kinematics of the SUITE checkout, and the quaternion of any rotation."""
from __future__ import annotations

import sys
from pathlib import Path

import numpy as np
import pytest
from stl import mesh as stl_mesh

from hydra_umc_editor_stl import assembly
from hydra_umc_editor_stl.assembly import PartPlacement

KINEMATICS = '''
from types import SimpleNamespace as NS
import numpy as np

def _at(x, y, z):
    m = np.eye(4)
    m[:3, 3] = (x, y, z)
    return m

ROBOT_REGISTRY = {
    "other": NS(mesh_dir="robots/other", family="ur", chain=None, mesh_offsets=None, home_pose_deg={}, link_names=[], mesh_files={}),
    "ur": NS(mesh_dir="robots/arm", family="ur", chain="c", mesh_offsets="o", home_pose_deg={"j": 1},
             link_names=["base", "tip", "missing"], mesh_files={"base": "base.stl", "tip": "tip.stl", "missing": "gone.stl"}),
    "quat": NS(mesh_dir="robots/quat", family="quat", chain=None, mesh_offsets=None, home_pose_deg={}, link_names=["a"], mesh_files={"a": "a.stl"},
               quat_config=NS(chain="c", mesh_offsets="o", root_axis_target="r", base_offset="b")),
    "odd": NS(mesh_dir="robots/odd", family="other", chain=None, mesh_offsets=None, home_pose_deg={}, link_names=["a"], mesh_files={"a": "a.stl"}),
}

def ur_mesh_world_transforms(chain, offsets, home):
    assert (chain, offsets, home) == ("c", "o", {"j": 1})
    return [_at(0, 0, 0), _at(0.5, 0, 1.0), _at(9, 9, 9)]

def quat_family_mesh_world_transforms(chain, offsets, root, base, home):
    assert (chain, offsets, root, base) == ("c", "o", "r", "b")
    return [_at(0, 2, 0)]
'''
PNP_RIG = '''
import numpy as np
MACHINE_MESH_DIRS = {"pnp": "pnp/machine"}
PNP_LINK_NAMES = ["gantry", "head"]
PNP_MESH_FILES = {"gantry": "gantry.stl", "head": "head.stl"}
PNP_STATIC_PART_OWNER = {"frame": "gantry", "lost": "head"}
PNP_STATIC_PART_FILES = {"frame": "frame.stl", "lost": "lost.stl"}

def pnp_world_link_transforms(*axes):
    assert axes == (0, 0, 0, 0, 0)
    out = {}
    for n, name in enumerate(PNP_LINK_NAMES):
        m = np.eye(4)
        m[:3, 3] = (0.1 * (n + 1), 0, 0)
        out[name] = m
    return out
'''


def write_part(path: Path, size: float) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    part = stl_mesh.Mesh(np.zeros(1, dtype=stl_mesh.Mesh.dtype))
    part.vectors[0] = np.array([[0, 0, 0], [size, 0, 0], [0, size, 0]], dtype=np.float32)
    part.save(str(path))


@pytest.fixture
def suite(tmp_path: Path, monkeypatch: pytest.MonkeyPatch) -> Path:
    root = tmp_path / "eco"
    checkout = root / assembly.SUITE_DIRNAME
    (checkout / ".git").mkdir(parents=True)
    render = checkout / "hydra_suite" / "render"
    render.mkdir(parents=True)
    (checkout / "hydra_suite" / "__init__.py").write_text("", encoding="utf-8")
    (render / "__init__.py").write_text("", encoding="utf-8")
    (render / "kinematics.py").write_text(KINEMATICS, encoding="utf-8")
    (render / "pnp_rig.py").write_text(PNP_RIG, encoding="utf-8")
    for name in [n for n in sys.modules if n == "hydra_suite" or n.startswith("hydra_suite.")]:
        monkeypatch.delitem(sys.modules, name)
    monkeypatch.setattr(sys, "path", list(sys.path))
    yield root
    for name in [n for n in sys.modules if n == "hydra_suite" or n.startswith("hydra_suite.")]:
        del sys.modules[name]


def test_without_a_checkout_or_without_the_kinematics_there_is_nothing_to_assemble(tmp_path: Path) -> None:
    assert assembly._load_suite_modules(tmp_path) is None
    (tmp_path / assembly.SUITE_DIRNAME).mkdir()  # a folder that is not a checkout is never imported from
    assert assembly._load_suite_modules(tmp_path) is None
    (tmp_path / assembly.SUITE_DIRNAME / ".git").mkdir()
    assert assembly._load_suite_modules(tmp_path) is None  # a checkout without the kinematics module
    assert assembly.assembled_transforms(tmp_path, "robots", "arm", tmp_path) is None


def test_a_checkout_that_fails_to_import_is_ignored_and_leaves_the_path_as_it_was(suite: Path) -> None:
    (suite / assembly.SUITE_DIRNAME / "hydra_suite" / "render" / "pnp_rig.py").write_text("raise RuntimeError('broken')", encoding="utf-8")
    before = list(sys.path)
    assert assembly._load_suite_modules(suite) is None
    assert sys.path == before


def test_the_path_gets_the_checkout_only_while_the_import_runs(suite: Path) -> None:
    before = list(sys.path)
    assert assembly._load_suite_modules(suite) is not None
    assert sys.path == before
    sys.path.append(str(suite / assembly.SUITE_DIRNAME))  # already there: it stays where the caller put it
    assert assembly._load_suite_modules(suite) is not None
    assert sys.path[-1] == str(suite / assembly.SUITE_DIRNAME)


def test_a_robot_of_the_ur_family_is_placed_part_by_part_in_the_unit_of_its_meshes(suite: Path, tmp_path: Path) -> None:
    model = tmp_path / "arm"
    write_part(model / "base.stl", 1.0)
    write_part(model / "tip.stl", 1.0)  # no gone.stl: a part that is not in the folder is not placed
    (model / "metadata.json").write_text('{"unit": "mm"}', encoding="utf-8")
    placed = assembly.assembled_transforms(suite, "robots", "arm", model)
    assert placed is not None and sorted(placed) == ["base.stl", "tip.stl"]
    assert placed["tip.stl"].position == pytest.approx((500.0, 0.0, 1000.0))
    assert placed["base.stl"].rotation_wxyz == pytest.approx((1.0, 0.0, 0.0, 0.0))
    (model / "metadata.json").write_text('{"unit": "m"}', encoding="utf-8")
    assert assembly.assembled_transforms(suite, "robots", "arm", model)["tip.stl"].position == pytest.approx((0.5, 0.0, 1.0))  # type: ignore[index]


def test_a_robot_of_the_quaternion_family_and_one_of_an_unknown_family(suite: Path, tmp_path: Path) -> None:
    quat = tmp_path / "quat"
    write_part(quat / "a.stl", 100.0)  # spans more than 5 units, so it is read as millimeters
    placed = assembly.assembled_transforms(suite, "robots", "quat", quat)
    assert placed is not None and placed["a.stl"].position == pytest.approx((0.0, 2000.0, 0.0))
    odd = tmp_path / "odd"
    write_part(odd / "a.stl", 1.0)
    assert assembly.assembled_transforms(suite, "robots", "odd", odd) is None


def test_a_robot_with_no_part_on_disk_gives_nothing(suite: Path, tmp_path: Path) -> None:
    empty = tmp_path / "arm"
    empty.mkdir()
    assert assembly.assembled_transforms(suite, "robots", "arm", empty) is None
    assert assembly.assembled_transforms(suite, "robots", "unknown", empty) is None


def test_a_pick_and_place_machine_places_its_links_and_its_static_parts(suite: Path, tmp_path: Path) -> None:
    model = tmp_path / "machine"
    for name in ("gantry.stl", "head.stl", "frame.stl"):  # lost.stl is missing
        write_part(model / name, 1.0)
    (model / "metadata.json").write_text('{"unit": "m"}', encoding="utf-8")
    placed = assembly.assembled_transforms(suite, "pnp", "machine", model)
    assert placed is not None and sorted(placed) == ["frame.stl", "gantry.stl", "head.stl"]
    assert placed["gantry.stl"].position == pytest.approx((0.1, 0.0, 0.0))
    assert placed["head.stl"].position == pytest.approx((0.2, 0.0, 0.0))
    assert placed["frame.stl"].position == placed["gantry.stl"].position  # a static part follows its owner
    bounds = assembly.assembled_bounds(model, placed)
    assert bounds is not None and bounds[0][0] == pytest.approx(0.1) and bounds[1][0] == pytest.approx(1.2)


def test_the_quaternion_of_any_rotation_gives_the_same_rotation_back() -> None:
    rng = np.random.default_rng(20260101)
    axes = [np.array(a, dtype=float) for a in ((1, 0, 0), (0, 1, 0), (0, 0, 1), (1, 1, 0), (1, 1, 1), (0, 1, 1))]
    angles = [0.0, 0.3, np.pi / 2, 2.0, np.pi - 1e-3, np.pi, np.pi + 0.4, 5.5]
    cases = [(axis / np.linalg.norm(axis), angle) for axis in axes for angle in angles]
    cases += [(v / np.linalg.norm(v), float(rng.uniform(0, 2 * np.pi))) for v in rng.normal(size=(40, 3))]
    for axis, angle in cases:
        k = np.array([[0, -axis[2], axis[1]], [axis[2], 0, -axis[0]], [-axis[1], axis[0], 0]])
        rotation = np.eye(3) + np.sin(angle) * k + (1 - np.cos(angle)) * (k @ k)
        quaternion = assembly._quaternion_wxyz(rotation)
        assert np.linalg.norm(quaternion) == pytest.approx(1.0, abs=1e-9), (axis, angle)
        assert assembly._rotation_matrix(quaternion) == pytest.approx(rotation, abs=1e-9), (axis, angle)


def test_the_placement_matrix_is_the_rotation_row_by_row_then_the_translation() -> None:
    half = np.sqrt(0.5)
    flat = assembly.placement_matrix(PartPlacement((1.0, 2.0, 3.0), (half, 0.0, 0.0, half)))  # a quarter turn about z
    assert flat[:9] == pytest.approx([0, -1, 0, 1, 0, 0, 0, 0, 1], abs=1e-12)
    assert flat[9:] == [1.0, 2.0, 3.0]


def test_bounds_follow_the_rotation_of_each_part_and_skip_what_has_no_box(tmp_path: Path) -> None:
    write_part(tmp_path / "a.stl", 2.0)
    half = np.sqrt(0.5)
    placements = {"a.stl": PartPlacement((10.0, 0.0, 0.0), (half, 0.0, 0.0, half)), "missing.stl": PartPlacement((0.0, 0.0, 0.0), (1.0, 0.0, 0.0, 0.0))}
    low, high = assembly.assembled_bounds(tmp_path, placements)  # type: ignore[misc]
    assert low == pytest.approx((8.0, 0.0, 0.0), abs=1e-6) and high == pytest.approx((10.0, 2.0, 0.0), abs=1e-6)
    assert assembly.assembled_bounds(tmp_path, {"missing.stl": placements["missing.stl"]}) is None
    assert assembly.assembled_bounds(tmp_path, {}) is None
