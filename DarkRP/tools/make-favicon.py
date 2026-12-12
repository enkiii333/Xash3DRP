#!/usr/bin/env python3
"""Regenerate the Xash3DRP favicon."""

from pathlib import Path


OUT = Path(__file__).resolve().parents[1] / "public" / "favicon.svg"
SVG = """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64">
  <rect width="64" height="64" rx="12" fill="#010a04" />
  <path
    d="M12 9h12l8 14 8-14h12L38 32l14 23H40l-8-14-8 14H12l14-23z"
    fill="#00ff41"
  />
</svg>
"""

OUT.write_text(SVG, encoding="utf-8")
print("wrote", OUT)
