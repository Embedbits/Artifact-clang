# clang – Artifact

Portable binary distribution of the LLVM tools **clang-tidy** (static analysis and coding rules check of C sources) and **clang-format** (source formatting). This repository is consumed by the Embedbits Platform Artifact Handler to download and configure both tools in embedded projects, so every build host uses the same pinned version.

The repository is split into branches by role: the `main` (`master`) branch you are reading now holds only this documentation, the CMake handler lives on the `Core` branch and the versioned binaries are published per version and platform as `Bin/<version>-<platform>`.

---

## Repository contents

```
main / master
└── README.md                     ← This document — no other content

Core
├── ArtifactConfig.cmake          ← Artifact handler (executable lookup, PATH setup, version query)
├── LICENSE.md
└── README.md

Bin
└── clang-<version>-<platform>.zip + .zip.hash   (one release per tag Bin/<version>-<platform>)
```

---

## Included components

Each Bin package holds only the parts of the official LLVM package that the tools need (the LLVM package itself has 0.3 to 1.9 GB per platform):

| Path | Content |
|---|---|
| `bin/clang-tidy(.exe)` | Static analysis and coding rules check |
| `bin/clang-format(.exe)` | Source formatting |
| `lib/clang/<major>/include/` | Built-in headers of clang (`stddef.h`, `stdint.h`, `arm_acle.h`, ...). clang-tidy finds them relative to its own folder - without them every source fails with `'stddef.h' file not found`. |
| `LICENSE.TXT` | License of the LLVM project (Apache License v2.0 with LLVM Exceptions) |

| Platform | LLVM package |
|---|---|
| `Win` | `clang+llvm-<version>-x86_64-pc-windows-msvc` |
| `Unix` | `LLVM-<version>-Linux-X64` (needs only libc, libstdc++ and libz of the system) |
| `DarwinARM` | `LLVM-<version>-macOS-ARM64` |

---

## Usage

The artifact is requested in `ArtifactsConfig.txt` of the project (or in `ARTIFACTS_HANDLER_REQ_LIST` of a preset):

```
clang;<Bin version>;<Core version>
```

for example `clang;latest;latest` or `clang;23.1.7;latest`. At configure time the artifacts handler downloads the requested Core and Bin version into its cache and calls `clang_ArtifactInit()`, which puts both tools on `PATH` and caches `CLANG_TIDY_EXECUTABLE` and `CLANG_FORMAT_EXECUTABLE`:

```cmake
set(CMAKE_C_CLANG_TIDY "${CLANG_TIDY_EXECUTABLE}")
```

---

## Versioning

Artifact versions correspond directly to the **official LLVM release versions** (GitHub release tags `llvmorg-X.Y.Z` of [llvm/llvm-project](https://github.com/llvm/llvm-project/releases)):

```
23.1.0, 23.1.1, ..., 23.1.7, ...
```

- Every final release from **23.1.0** on is imported, release candidates (`-rcN`) are not.
- LLVM does not publish every platform for every release (e.g. no macOS ARM64 package of 23.1.0, 23.1.6 and 23.1.7 at the time of writing). Such a release has no Bin release of that platform until LLVM publishes the package - the next run of the importer imports it then.

New versions are imported by `Clang_Importer.sh` of the repository Artifacts_Handler (pipeline `Artifacts_Publish`): it downloads the official LLVM package of every platform, extracts the parts listed above, packs them as `.zip` with a SHA-256 hash file and publishes them as `Bin/<version>-<platform>` - as a commit with the ZIP and hash on the `Bin` branch (Azure DevOps) or as a GitHub Release with both files as assets (GitHub).

---

## Notes

- **No installation required** — the binaries are portable, the platform needs only CMake and Git.
- **Offline use** is supported once the artifact is cached locally.

---

## License

The distributed LLVM binaries are licensed under the **Apache License v2.0 with LLVM Exceptions** (`LICENSE.TXT` in every Bin package, [llvm.org/LICENSE.txt](https://llvm.org/LICENSE.txt)).

The CMake handler scripts of the `Core` branch are licensed under **CC BY-NC 4.0**.

---

## Authors

- **Mr.Nobody** — [embedbits.com](https://embedbits.com)

---

## Useful Links

- [LLVM releases](https://github.com/llvm/llvm-project/releases)
- [clang-tidy documentation](https://clang.llvm.org/extra/clang-tidy/)
- [clang-format documentation](https://clang.llvm.org/docs/ClangFormat.html)
- [Embedbits Github](https://github.com/Embedbits)
- [CC BY-NC 4.0 License](https://creativecommons.org/licenses/by-nc/4.0/)
