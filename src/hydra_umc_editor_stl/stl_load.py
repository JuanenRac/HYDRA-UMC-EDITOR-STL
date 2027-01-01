# =============================================================================
# HYDRA-UMC-EDITOR-STL - Reading a whole STL file: stl_load.py
# Copyright (C) 2026 JuanenRac (Electro Hobby 3D) <electrohobby3d@gmail.com>
# GPL-3.0-or-later - see LICENSE
# =============================================================================
"""numpy-stl reads only the first `solid` of a text STL. Saving what it read would drop every other solid, so a text
file with several solids is read solid by solid and joined."""
from __future__ import annotations

import io
import re
from pathlib import Path

import numpy as np
from stl import mesh as stl_mesh

_END_OF_SOLID = re.compile(rb"(?im)^[ \t]*endsolid[^\n]*\n?")


def load_stl(path: Path | str) -> stl_mesh.Mesh:
    """Every triangle of the file. Raises what numpy-stl raises for a file it cannot read."""
    data = Path(path).read_bytes()
    head = data[:2048].lstrip().lower()
    if head.startswith(b"solid") and b"facet" in head and data.lower().count(b"endsolid") > 1:
        starts = [0, *(match.end() for match in _END_OF_SOLID.finditer(data))]
        blocks = [data[a:b].strip() + b"\n" for a, b in zip(starts, starts[1:], strict=False)]
        if data[starts[-1]:].strip():
            raise ValueError("the text after the last solid is not a complete solid")
        solids = [stl_mesh.Mesh.from_file(str(path), fh=io.BytesIO(block), speedups=False) for block in blocks]
        return stl_mesh.Mesh(np.concatenate([solid.data for solid in solids]), calculate_normals=False)
    return stl_mesh.Mesh.from_file(str(path))
