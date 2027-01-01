# =============================================================================
# HYDRA-UMC-EDITOR-STL - Numbers typed by a person: typed_number.py
# Copyright (C) 2026 JuanenRac (Electro Hobby 3D) <electrohobby3d@gmail.com>
# GPL-3.0-or-later - see LICENSE
# =============================================================================
"""A number written with a decimal point or a decimal comma. Anything else is refused: a text that is only read in
part ("25,4" as 25) would rewrite a part with a size nobody asked for."""
from __future__ import annotations

import re

from .finite import is_finite

_NUMBER = re.compile(r"[+-]?(?:\d+(?:[.,]\d*)?|[.,]\d+)(?:[eE][+-]?\d+)?")


def parse_number(text: str, empty: float) -> float | None:
    """The number in `text`, `empty` when the field is blank, or None when it is not a finite number."""
    value = text.strip()
    if not value:
        return empty
    if not _NUMBER.fullmatch(value):
        return None
    number = float(value.replace(",", "."))
    return number if is_finite(number) else None
