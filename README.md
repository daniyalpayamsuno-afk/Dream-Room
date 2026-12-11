# DREAM ROOM · Blue Hour

D.A PRODUCTION native reverb, chorus and pitch movement effect. This edition applies the approved Blue Hour interface to the existing DREAM ROOM 1.0 processor, parameter IDs, saved state and 50 factory presets.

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

Find the bundles under `build/DreamRoom_artefacts/Release/VST3` and `build/DreamRoom_artefacts/Release/AU`. The two GitHub Actions jobs additionally compile and run the included standalone DSP checks and inspect the resulting bundles.

## Controls and audio

DREAM shapes the reverb decay and modulation intensity. The reverb group sets size, decay, pre-delay and damping. The modulation group sets chorus, drift, width and dry/wet mix, with Depth beside the motion display. The bottom row adjusts tone, cut filters and output.

The engine accepts mono and stereo. It mixes the dry output with a reverb based on an eight-line feedback delay network and moving fractional delays. DSP and stable automation IDs are carried forward from DREAM ROOM 1.0. The plug-in reports no processing latency and a 30-second tail estimate. The preset menu opens the 50 factory presets and user save/load. User settings use the `.dreamroom` extension. Copy places the parameter state XML on the clipboard.

## Artwork

`Artwork/Approved-Reference.png` is the accepted design. `Artwork/Masters` contains the separate room background and dial face originals. The 4:3 geometry, expanded set of controls and 1056 × 792 default editor follow the selected Moonlit Bedroom layout. The included artwork uses transparent glass, typography and icons over the clean room plate. The editor draws the needles, readouts, active arcs, motion and spectrum natively.

`QA` contains offline previews and a side-by-side comparison. Its 3× and 5× PNGs are full-size compositions of the independent layers. The room raster is resampled at the larger preview dimensions. The active display in the stills is illustrative. The plugin uses processor data in the running editor.

See [Visual QA](QA/visual-qa.md) and [Artwork integration](Documentation/Blue-Hour-Artwork.md). Native compilation and DAW behavior for this edition have yet to be verified.
