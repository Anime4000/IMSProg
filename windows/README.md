# Windows build

Builds a portable `IMSProg_win-amd64` folder (and a `.zip` of it) with MSYS2, without
changing the upstream sources: CMake copies them into `windows/build/src` and applies
`windows/patches/*.patch` to the copy.

`libusb-1.0.dll` in the folder is [libusb341](https://github.com/Anime4000/libusb341), so a
CH341A works through WCH's own driver (no libusbK/WinUSB driver needed). MSYS2's libusb is
shipped next to it as `libusb-1.0.orig.dll` for everything else: CH347, FT232H (through
`libftdi1.dll`) and a CH341A that is still on libusbK/WinUSB.

## Requirements

- MSYS2, **UCRT64** shell (MINGW64 also works)
- libusb341 cloned next to this repository (`..\libusb341`), or pass `-DLIBUSB341_DIR=...`
- Packages (once): `./windows/build.sh --deps`

## Build

```bash
cd windows/build
cmake .. -G Ninja
cmake --build .
```

or simply `./windows/build.sh` (`--clean` for a fresh build folder).

Output in `windows/build/`:

- `IMSProg_win-amd64/` — `IMSProg.exe`, `IMSProg_editor.exe`, `IMSProg_database_update.exe`,
  the chip database `IMSProg.Dat`, translations, Qt, the runtime DLLs, `libftdi1.dll`,
  `libusb-1.0.dll` (libusb341), `libusb-1.0.orig.dll` and `ch341probe.exe`
- `IMSProg_v<version>_win-amd64.zip`

## Icons and version info

Each program gets its own icon (`<program>.ico`) and version info (`IMSProg.rc.in`) at build
time. The version comes from the top-level `CMakeLists.txt`. The `FileVersion` and
`ProductVersion` texts are `<version>+<git hash>`, e.g. `1.9.2+8081d55`; the binary version
fields hold numbers only, so there it is `1.9.2.<WIN_BUILD>`.

## Options

| Option | Default | Effect |
|---|---|---|
| `-DWIN_BUILD=<n>` | `0` | Fourth number of the binary file version (`1.9.2.<n>`) |
| `-DLIBUSB341_DIR=<path>` | `../../libusb341` | libusb341 checkout |
| `-DUSE_LIBUSB341=OFF` | `ON` | Link MSYS2's libusb instead (CH341A then needs libusbK/WinUSB) |
| `-DIMS_CONSOLE=ON` | `OFF` | Keep the console window for debug output |
| `-DIMS_DEPLOY=OFF` | `ON` | Do not rebuild the portable folder on every build (`--target deploy` still does) |

## Where the programs look for files

- **Chip database**: `%APPDATA%\imsprog\IMSProg.Dat` first (written by the database updater and
  the editor), then the `IMSProg.Dat` next to the programs. After installing a newer IMSProg,
  delete the one in `%APPDATA%` to use the newer database that comes with it.
- **Settings**: `%APPDATA%\imsprog\config.ini`
- **Translations**: next to the programs

## Patches

`patches/*.patch` are applied in name order. A patch that upstream already merged is
skipped; one that no longer applies stops the configure step. To add one, commit the
change in a scratch branch and run `git format-patch -1 <commit> -o windows/patches`.

- `0001`: start the chip editor from the program's own folder instead of the working
  directory, and suggest the `%APPDATA%` database when the editor saves
