# NoirBox

A multi-platform compatibility runtime and toolkit written in Noira, in the spirit of Wine and Tinydroid. It is **not** a virtual machine or a container: it reads programs for other platforms and, over time, runs them on the host by providing what they expect from their system.

Version 0.0.9 runs x86-64 Noira programs for Linux and Android on Windows, including live HTTPS browsing in Lorizon Browser. Their machine code runs inside the `noirbox` process. It also audits binaries and apps, and runs the int-only methods of Android DEX files.

**This is no sandbox.** A program that you run can do whatever you can on your system, so only run what you trust.

## Architecture

| Layer | What it does | In 0.0.9 |
|---|---|---|
| Host Shell | the `noirbox` command on your system | yes |
| Execution Engines | run guest code | native x86-64 on Windows, Dalvik interpreter for int methods |
| Virtual OS Core | system calls, files, memory, processes | the system calls and Bionic functions that small Noira programs need |
| Platform Personalities | Android, Linux, Windows, macOS / iOS | compatibility audits, `x86_64` Linux ELF and Android `libmain.so` |

## Roadmap

1. Done in v0.0.1: binary and APK auditor, DEX virtual machine
2. Done in v0.0.2: native runner for x86-64 Linux and Android ELF programs on Windows
3. Lorizon Browser has a window in v0.0.5 and mouse and keyboard input in v0.0.6. Version 0.0.7 adds outbound TCP, connected UDP, socket polling and positional file reads. Android apps can read the first Windows IPv4 DNS server through `net.dns1`.
4. ARM64 ↔ x86-64 translator
5. Android: AOSP framework and GLES
6. Windows PE and Apple Mach-O programs

## Lorizon Browser on Windows

Build [Lorizon Browser](https://github.com/Nolygon/LorizonBrowser) for Android with x86-64 support. From the NoirBox checkout, run the APK directly.

```powershell
.\build\noirbox.exe run ..\LorizonBrowser\build\LorizonBrowser.apk
```

Click to tap and hold the left mouse button to drag in the 412 × 860 window. Open Tabs and tap New tab, or click the address bar, type `norizon:settings` and press Enter. Drag the Tabs sheet down to dismiss it. Close the window with its title bar.

The launcher in `preview-lorizon.ps1` uses the same command with sibling checkouts. To capture the first frame without opening a window, set `NOIRBOX_FRAME` to an absolute BMP output path before running the same command. Clear it afterwards.

Noira's first Android pipe carries the activity events. NoirBox sends the screen, usable rectangle and focus, then polls the pipe on the single guest thread. The app draws into a persistent 32-bit software buffer. Windows displays its pixels directly. Like [TinyDroid's host](https://github.com/zhinea/tinydroid/blob/HEAD/host/src/main.rs), the display code lives on the host side. This implementation targets Noira's native Android activity protocol.

## Quickstart

```powershell
noira test tests.na
New-Item -ItemType Directory -Force build | Out-Null
noira build main.na --out build/noirbox.exe
.\build\noirbox.exe audit app.apk
.\build\noirbox.exe run hello.apk
```

## Commands

| Command | What it does |
|---|---|
| `noirbox inspect FILE` | says what an APK, DEX, ELF, PE, Mach-O or ZIP file is |
| `noirbox audit [--api N] FILE` | checks whether an APK, ELF, PE or Mach-O file can run on its platform; `--api` sets the Android version for APKs (default: the app's `minSdkVersion`) |
| `noirbox dex FILE.dex\|APP.apk` | lists the classes and methods, of all of `classes.dex`, `classes2.dex` and on (up to the first missing one) in an APK |
| `noirbox dex FILE --exec Class.method [INT...]` | runs a static method with int arguments, from the first DEX file that has it; with several it says which |
| `noirbox run PROGRAM.elf [WORD...]` | runs an x86-64 program for Linux on Windows, with these words |
| `noirbox run APP.apk` | runs the `lib/x86_64/libmain.so` of an app on Windows, and prints its log |
| `noirbox platforms` | shows the layers and the state of each platform |
| `noirbox --version`, `-v` | shows the version |
| `noirbox --help`, `-h` | shows the usage |

Exit codes: `0` for success, `1` when `audit` finds an error or a file can't be read, `2` for a wrong command. `run` exits with the code of the program: `127` when it called a function that isn't there yet, and `139` when it crashed.

An ELF file on its own is audited as a program for Linux, so an Android library reports that it needs Bionic. Audit the APK to check it for Android.

## Environment and C functions

A program or app sees `HOME`, `TMPDIR`, `PATH`, `LANG`, `USER`, `TEMP` and `TMP` of the host, and no other variable. Where Windows lacks `HOME`, `TMPDIR` or `USER`, they come from `USERPROFILE`, `TEMP` and `USERNAME`. The values are as Windows has them, so `PATH` has `;` and `\`.

Version 0.0.3 adds `getenv`, `memcmp`, `nanosleep` and `bsearch`.

Version 0.0.4 adds guest-only `setenv`, C runtime error messages through `strerror`, and basic file operations for Android. Apps can use `open`, `mkdir`, `stat`, `fstat`, `unlink`, `rmdir` and their applicable `*at` forms. Relative paths require `AT_FDCWD`. Only zero flags work for `fstatat`. Windows supplies the permissions and timestamps. Linux programs can also create and remove directories, check paths and delete files.

Noira apps can resolve `android_app` from their own `libmain.so`.

## What `run` can't do yet

- Programs from other compilers than Noira, and static programs with a C library. They ask Linux in ways that `run` doesn't look for.
- Threads: `pthread_create` runs the new thread to its end before it gives back.
- Listing a folder works since v0.0.9. File operations relative to a directory descriptor, starting programs, and listening sockets. A missing system call returns `ENOSYS` and is named on stderr.
- Mouse input emulates one finger. Use a drag instead of the scroll wheel. Keyboard text and editing keys use the Noira Android keyboard channel. Clipboard sync, multitouch and the on-screen keyboard are unavailable.
- The looper supports the activity pipe, touch queue and keyboard channel. Polling mixed files and sockets, dynamic libraries and symlink resolution are unavailable.

## License

Apache License 2.0. Copyright 2026 Nolygon / Khoa D. Vo
