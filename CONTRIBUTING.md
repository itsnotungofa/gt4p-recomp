# Contributing

Use C++20 for runtime components and Python 3 standard library for local tooling. Keep interfaces small and document ownership and failure behavior.

Run the CMake build and CTest suite described in README.md. Add synthetic regression tests for parser, decoder and patch changes. Mark unverified PAL-specific findings TODO(PAL-RE). Release metadata changes need independently reviewable provenance without redistributing game data.

Do not submit ISOs, ELF or IRX files, BIOS dumps, game code, extracted assets, proprietary traces or generated translations. Inspect the staged diff and file list before opening a pull request. Keep local manifests and configuration out of commits.

