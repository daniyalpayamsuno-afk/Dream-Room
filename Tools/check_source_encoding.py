#!/usr/bin/env python3
"""Guard against mojibake in the plug-in UI.

MSVC treats narrow string literals using the machine code page unless /utf-8 is
active, and JUCE copies those bytes into juce::String as UTF-8. A literal such
as "…" therefore reaches the editor as "â€¦" on a Western Windows install.

The rule for this repository is simple: C++ sources stay ASCII-only. Write
Unicode glyphs with juce::String::charToString (codePoint) instead, for example

    previous { juce::String::charToString (0x2039) };   // left single angle quote
    menu.addItem (100, juce::String ("Load user preset") + juce::String::charToString (0x2026));

Run from the repository root: python3 Tools/check_source_encoding.py
"""

import pathlib
import sys

SOURCE_SUFFIXES = {".c", ".cc", ".cpp", ".cxx", ".h", ".hh", ".hpp", ".hxx", ".mm", ".m"}
SKIP_DIRECTORIES = {".git", "build", "_deps", "JuceLibraryCode", "node_modules"}


def main() -> int:
    root = pathlib.Path(__file__).resolve().parents[1]
    offenders = []

    for path in sorted(root.rglob("*")):
        if not path.is_file() or path.suffix.lower() not in SOURCE_SUFFIXES:
            continue
        if SKIP_DIRECTORIES.intersection(path.relative_to(root).parts):
            continue
        data = path.read_bytes()
        if any(byte >= 0x80 for byte in data):
            offenders.append(path.relative_to(root))

    if offenders:
        print("Non-ASCII bytes found in C++ sources:")
        for path in offenders:
            print(f"  {path}")
        print("Use juce::String::charToString (codePoint) instead of a literal glyph.")
        return 1

    print(f"Source encoding check passed: C++ sources are ASCII-only.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
