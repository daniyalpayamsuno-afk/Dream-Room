# Native builds and validation

The `DREAM ROOM native builds` workflow (`.github/workflows/build.yml`) produces both binaries from
this source tree. Every job compiles the standalone DSP checks in `Tests/DSPTests.cpp` with
`ctest` before packaging.

| Job | Runner | Toolchain | Produced bundle |
| --- | --- | --- | --- |
| `Windows x64 VST3` | `windows-2022` | Visual Studio 2022, x64 | `DREAM ROOM.vst3` for `Contents/x86_64-win` |
| `macOS Universal AU` | `macos-15` | Ninja + AppleClang, `arm64;x86_64`, deployment target 11.0 | `DREAM ROOM.component` with a universal `Contents/MacOS/DREAM ROOM` |

## Validation performed by the workflow

Windows:

* the VST3 bundle must exist and must contain a non-trivial `*.vst3` module;
* the bundle is archived with `Compress-Archive`.

macOS:

* the `.component` bundle is located anywhere under `build/`;
* `CFBundleExecutable` and `AudioComponents` are read from `Info.plist` and printed;
* the bundle is ad hoc signed and verified with `codesign --verify --deep --strict`;
* the main binary must contain both `arm64` and `x86_64` (`lipo -archs`);
* the component is copied to `~/Library/Audio/Plug-Ins/Components`, `AudioComponentRegistrar` is
  restarted and `auval -v aufx DrRm DaPr` is run. Its complete log is uploaded as
  `auval-report.txt` next to the archive.

The last recorded run reported `x86_64 arm64` and `AU VALIDATION SUCCEEDED.`

## Artifacts and install

| Artifact | Archive | Install |
| --- | --- | --- |
| `DREAM-ROOM-Windows-x64-VST3` | `DREAM-ROOM-Blue-Hour-Windows-x64-VST3.zip` | Unzip into `C:\Program Files\Common Files\VST3` |
| `DREAM-ROOM-macOS-Universal-AU` | `DREAM-ROOM-Blue-Hour-macOS-Universal-AU.zip` | Unzip into `~/Library/Audio/Plug-Ins/Components` and restart the host |

Artifacts are attached to every run of the workflow. Manually dispatched runs and pushes to `main`
additionally refresh the rolling release **DREAM ROOM · Blue Hour 1.0.0 native builds**
(`v1.0.0-blue-hour`) with the same archives, so the binaries stay downloadable after the artifact
retention period.

The macOS bundle is ad hoc signed for validation only. Developer ID signing, hardened runtime and
notarization for distribution are separate release steps.

## Text encoding

MSVC compiles narrow literals with the machine code page unless `/utf-8` is active, and JUCE reads
those bytes as UTF-8. The left/right preset arrows and the popup menu ellipsis were therefore
displayed as `â...` on Western Windows installations. The build now passes
`/utf-8 /source-charset:utf-8 /execution-charset:utf-8` to every target, and the C++ sources are kept
ASCII-only: Unicode glyphs are created at runtime with `juce::String::charToString (codePoint)`.
`Tools/check_source_encoding.py` fails the workflow when a source file contains a byte above 0x7F.

## Known limitations

`auval` runs on macOS only; a DAW loading pass and listening test still have to be done in a host on
each platform. Windows SmartScreen may warn about the unsigned VST3 until it is code signed.
