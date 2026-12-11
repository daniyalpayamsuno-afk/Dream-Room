# DREAM ROOM · Blue Hour

D.A PRODUCTION native reverb, chorus and pitch movement effect. This edition applies the approved Blue Hour interface to the existing DREAM ROOM 1.0 processor, parameter IDs, saved state and 50 factory presets.

## Downloads

Ready-to-install binaries are attached to the rolling release
[DREAM ROOM · Blue Hour 1.0.0 native builds](https://github.com/daniyalpayamsuno-afk/Dream-Room/releases/tag/v1.0.0-blue-hour):

* **Windows x64 VST3** — `DREAM-ROOM-Blue-Hour-Windows-x64-VST3.zip`
* **macOS Universal AU** (Apple Silicon and Intel) — `DREAM-ROOM-Blue-Hour-macOS-Universal-AU.zip`
* **AU validation log** — `auval-report.txt` (`AU VALIDATION SUCCEEDED.`)

The same archives are uploaded as workflow artifacts on every run of
`.github/workflows/build.yml`.

## Build from this source

Extract the ZIP into the root of a GitHub repository, including the hidden `.github` directory. In GitHub Actions, choose **DREAM ROOM native builds** and run the workflow. The Windows job packages a 64-bit VST3 bundle. The macOS job builds a Universal Audio Unit for Apple Silicon and Intel and archives its component with executable permissions. The macOS workflow uses ad hoc signing for its own validation. Distribution signing and notarization are separate release steps.

The build requires CMake 3.22+, Git and a native C++ toolchain. CMake downloads JUCE 8.0.8 on the first configuration, or accepts an existing checkout via `-DDREAMROOM_JUCE_DIR=/path/to/JUCE`. Check the JUCE license for your distribution. The graphics are embedded from `Assets`. Python and PowerShell are only needed if regenerating artwork or documentation.

Windows with Visual Studio 2022 and Desktop development with C++:

```powershell
cmake -S . -B build -G "Visual Studio 17 2022" -A x64
cmake --build build --config Release --target DreamRoom_VST3
```

macOS with Xcode:

```sh
cmake -S . -B build -G Xcode '-DCMAKE_OSX_ARCHITECTURES=arm64;x86_64' -DCMAKE_OSX_DEPLOYMENT_TARGET=11.0
cmake --build build --config Release --target DreamRoom_AU
```

Find the bundles under `build/DreamRoom_artefacts/Release/VST3` and `build/DreamRoom_artefacts/Release/AU`. The two GitHub Actions jobs additionally compile and run the included standalone DSP checks, inspect the resulting bundles, run `auval` on the Audio Unit and upload ready-to-install archives:

| Platform | Artifact | Contents |
| --- | --- | --- |
| Windows 10/11 x64 | `DREAM-ROOM-Windows-x64-VST3` | `DREAM-ROOM-Blue-Hour-Windows-x64-VST3.zip` |
| macOS 11+ (Apple Silicon and Intel) | `DREAM-ROOM-macOS-Universal-AU` | `DREAM-ROOM-Blue-Hour-macOS-Universal-AU.zip`, `auval-report.txt`, `auval-list.txt` |

Unzip the Windows archive into `C:\Program Files\Common Files\VST3`. Unzip the macOS archive into `~/Library/Audio/Plug-Ins/Components` (create the folder if needed) and restart the host. The macOS build is ad hoc signed for validation; notarization for distribution is a separate release step.

## Controls and audio

DREAM shapes the reverb decay and modulation intensity. The reverb group sets size, decay, pre-delay and damping. The modulation group sets chorus, drift, width and dry/wet mix, with Depth beside the motion display. The bottom row adjusts tone, cut filters and output.

The engine accepts mono and stereo. It mixes the dry output with a reverb based on an eight-line feedback delay network and moving fractional delays. DSP and stable automation IDs are carried forward from DREAM ROOM 1.0. The plug-in reports no processing latency and a 30-second tail estimate. The preset menu opens the 50 factory presets and user save/load. User settings use the `.dreamroom` extension. Copy places the parameter state XML on the clipboard.

## Artwork

`Artwork/Approved-Reference.png` is the accepted design. `Artwork/Masters` contains the separate room background and dial face originals. The 4:3 geometry, expanded set of controls and 1056 × 792 default editor follow the selected Moonlit Bedroom layout. The included artwork uses transparent glass, typography and icons over the clean room plate. The editor draws the needles, readouts, active arcs, motion and spectrum natively.

`QA` contains offline previews and a side-by-side comparison. Its 3× and 5× PNGs are full-size compositions of the independent layers. The room raster is resampled at the larger preview dimensions. The active display in the stills is illustrative. The plugin uses processor data in the running editor.

See [Visual QA](QA/visual-qa.md), [Artwork integration](Documentation/Blue-Hour-Artwork.md) and [Native builds](Documentation/Native-Builds.md).

## Source fixes in this revision

Undo and redo now work for every rotary because the parameter attachments are bound to the processor undo manager. Program changes notify the host through `updateHostDisplay`, so the preset name and automation follow the selection in the plug-in and in the DAW. `processBlock` guards zero-length and multi-channel buffers, clears unused output channels and keeps mono output at unity. `setStateInformation` rejects null or empty data, and `prepareToPlay` resets the smoothed parameter state and telemetry so a device change cannot ramp from stale values. The standalone DSP checks gained regression coverage for pre-delay, mono collapse at zero width, silence handling and the modulation range. The preset arrows and the preset menu ellipsis are now built with `juce::String::charToString`, and every C++ source is ASCII-only, so MSVC can no longer turn `‹ › …` into `â...` on a Western code page. `Tools/check_source_encoding.py` guards the rule in CI.
