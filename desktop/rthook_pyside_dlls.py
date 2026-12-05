import os
import sys
from pathlib import Path

if hasattr(sys, "_MEIPASS"):
    base = Path(sys._MEIPASS)
    for d in (base / "PySide6", base / "shiboken6"):
        if d.is_dir() and hasattr(os, "add_dll_directory"):
            os.add_dll_directory(str(d))
