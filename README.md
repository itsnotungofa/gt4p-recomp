# GT4 Prologue recomp scaffold

An independent, source-only bring-your-own-game project scaffold for the European PlayStation 2 release of Gran Turismo 4 Prologue. This is an early development base. It cannot boot or play the game. No game files, BIOS, executable, or proprietary code are included.

## Build and test

Requirements are CMake 3.20+, a C++20 compiler and Python 3.9+. From the repository root run

~~~sh
cmake -S . -B build -DBUILD_TESTING=ON
cmake --build build --config Debug
ctest --test-dir build -C Debug --output-on-failure
~~~

Tests use synthetic data only. No game or network access is needed to build or test.

## Native launcher

`gt4p_launcher` is a compiled desktop application. CMake builds a Windows `.exe`, a macOS `.app`, or a Linux GTK4 executable. No Python runtime is needed by the launcher. On Windows, build and start it with `Launch.cmd`:

~~~sh
cmake -S . -B build -DBUILD_TESTING=OFF -DBUILD_GUI_LAUNCHER=ON
cmake --build build --config Release --target gt4p_launcher
~~~

On Linux, install GTK4 development files before configuring. Select your PAL ISO and choose Verify PAL game to check SYSTEM.CNF, the European serial, and whole-image SHA-256 against the included SCES-52438 manifest. Save setup stores the ISO and optional BIOS location in your operating system's user configuration folder. The BIOS path is saved for future runtime integration; this build does not load a BIOS. The app does not boot or play the game yet.

GitHub Actions builds launcher artifacts for Windows, macOS, and Linux. The source archive contains code and manifests only.

## Local BYOG workflow

1. Make a local 2048-byte-sector ISO from your own PAL disc using a method permitted in your jurisdiction. Keep it outside the repository.
2. Use manifests/pal/sces-52438.json for the identified European revision. For another revision, copy manifest.example.json to a local manifest and populate it from independently verified metadata. See manifests/pal/README.md for provenance and the schema.
3. Run the extractor with your local paths.

~~~sh
python tools/extractor/extract.py extract --iso /path/to/disc.iso --manifest manifests/pal/sces-52438.json
python tools/extractor/extract.py verify-elf --elf build/game_data/ee.elf --manifest manifests/pal/sces-52438.json
~~~

The second command assumes the manifest names the EE output ee.elf. The extractor checks the image hash, SYSTEM.CNF boot serial, each listed file hash and the EE ELF header before publishing build/game_data. A mismatch fails without publishing partial output. Existing output is never intentionally overwritten. Move the directory aside before extracting again.

A manifest is a trust anchor. The included SCES-52438 SHA-256 values were derived from an image matching the published Redump-derived SHA-1 and size. See manifests/pal/README.md for provenance. A locally invented hash cannot establish that a dump is PAL. Only SCES and SLES serial prefixes are accepted by the current gate.

## Bootstrap diagnostics

After verification and extraction, inspect the load headers with

~~~sh
python tools/extractor/extract.py plan-elf --elf build/game_data/ee.elf --manifest manifests/pal/sces-52438.json
~~~

The CMake target elf_probe tests loading an already verified ELF into a caller-defined memory window. Supply the ELF path, window base and byte size in decimal or hexadecimal. It validates segment bounds and initializes zero-filled memory. It does not execute instructions. TODO(PAL-RE): validate bootstrap behavior and CORE.GT4 loading.

## Bounded boot trace

After building and extracting the supported ISO, run the diagnostic interpreter on Windows with

~~~sh
python tools/extractor/extract.py trace-elf --elf build/game_data/ee.elf --manifest manifests/pal/sces-52438.json --runner build/Release/boot_trace.exe --steps 12000000 --boot-hle --iop-hle --iso /path/to/disc.iso
~~~

For an optimized runner, build with `cmake --build build --config Release`. Add
`--profile-pcs` to the trace command to sample frequently executed guest addresses
and register values. `--pad-buttons fff7` holds Start in the synthetic controller;
the 16-bit mask is active-low, and `ffff` means all buttons released. Keep detailed
traces local.

The wrapper verifies the ELF and each catalog file against the manifest before starting the runner. With --iso it also checks the boot identity, and the runner hashes the opened ISO before enabling read-only sector access and experimental CDVD initialization. Hashing the entire ISO takes time. A Release build is recommended. Adjust the runner path for your build generator. The launcher can locate the runner or ask for its path.

The interpreter stops on unsupported instructions, memory accesses or services. Exit code 3 indicates a diagnostic stop. A zero exit means the instruction budget was reached. Boot HLE and the synthetic IOP are experimental. Selected SIF and read-only FILEIO operations, CDVD initialization, disk-ready, media mode and 2048-byte sector reads, VIF source-chain uploads and normal GIF transfers are modeled. CDVD reads copy synchronously and use a simplified completion path. The LOADFILE version probe reads the library version marker from the verified IOPRP's parsed LOADFILE entry; module execution is unsupported. GIF image data is queued for inspection and is not rendered. Real IOP execution, general DMA, scheduling, complete floating-point and VU execution, and rendering remain unimplemented. These semantics need reference validation.

For startup comparisons, `--memory-card none`, `--memory-card formatted`, and `--memory-card unformatted` select synthetic empty-slot responses. The trace never accesses a memory-card image or save files.

The trace is an investigative interpreter. The static C++ emitter remains limited to straight-line ADDIU. See docs/boot-status.md for the current checkpoint.

For local configuration, copy config/example.json to config/local.json, set paths.iso and paths.manifest, and optionally set paths.bios to a local BIOS file or folder. Then run

~~~sh
python tools/extractor/extract.py from-config --config config/local.json
python tools/extractor/extract.py check-config --config config/local.json
~~~

Relative paths in this configuration resolve against the repository root. The CLI validates controller, graphics and patch settings. Extraction consumes the paths section. Host configuration loading and application are still pending. Vulkan and SDL3 backend names are reserved for future integrations.

## Architecture

- tools/extractor reads the primary ISO 9660 tree and extracts only explicitly listed EE, IOP, overlay and container files. Raw-sector images, multi-extent files and automatic overlay discovery are unsupported.
- core/recomp contains ELF32/MIPS validation, a straight-line ADDIU decoder and C++ emitter, mapped memory views, and interfaces for syscalls, COP0, COP2, VU and state hooks. Unknown instructions stop lifting. Control flow, delay slots, full 128-bit register semantics, relocation and runtime execution remain unimplemented.
- core/renderer defines GIF translation and backend interfaces with a null backend. Vulkan and SDL3 integrations, GS state, texture transfers and scaling implementation remain future work.
- core/audio provides a bounded single-producer/single-consumer stereo ring. SPU2 mixing and IOP scheduling remain future work.
- manifests/pal holds release metadata and separate symbol, relocation and VU manifests. TODO(PAL-RE) marks unresolved game-specific work.
- patches contains a registry and disabled placeholders for timing, widescreen and compatibility work. No patch addresses or game bytes are supplied.

## Development boundaries

Implement and validate each instruction and hardware behavior against independently obtained observations. Bind patches and relocation tables to the verified release, check expected bytes before writes, and include deterministic state versioning and tests. Never commit game data, generated translations containing game code, BIOS files or proprietary captures. Keep generated material under build/ and inspect staged changes before publishing.

The MIT license covers this repository's original code and documentation. Game names belong to their respective owners. This project is unaffiliated with the rights holders.

