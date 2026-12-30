# NoirBox

A multi-platform compatibility runtime and toolkit written in Noira, in the spirit of Wine and Tinydroid. It is **not** a virtual machine or a container: it reads programs for other platforms and, over time, runs them on the host by providing what they expect from their system.

Version 0.0.1 audits binaries and apps, and runs the int-only methods of Android DEX files. It does not run native programs or whole apps yet.

## Architecture

| Layer | What it does | In 0.0.1 |
|---|---|---|
| Host Shell | the `noirbox` command on your system | yes |
| Execution Engines | run guest code | Dalvik interpreter for int methods |
| Virtual OS Core | system calls, files, memory, processes | Linux system call names only |
| Platform Personalities | Android, Linux, Windows, macOS / iOS | compatibility audits |

## Roadmap

1. v0.0.1: binary and APK auditor, DEX virtual machine
2. Native runner for Linux and Android ELF programs
3. ARM64 ↔ x86-64 translator
4. Android: AOSP framework and GLES
5. Windows PE and Apple Mach-O programs

## Quickstart

```powershell
noira test tests.na
New-Item -ItemType Directory -Force build | Out-Null
noira build main.na --out build/noirbox.exe
.\build\noirbox.exe audit app.apk
```

## Commands

| Command | What it does |
|---|---|
| `noirbox inspect FILE` | says what an APK, DEX, ELF, PE, Mach-O or ZIP file is |
| `noirbox audit [--api N] FILE` | checks whether an APK, ELF, PE or Mach-O file can run on its platform; `--api` sets the Android version for APKs (default: the app's `minSdkVersion`) |
| `noirbox dex FILE.dex\|APP.apk` | lists the classes and methods (of `classes.dex` in an APK) |
| `noirbox dex FILE --exec Class.method [INT...]` | runs a static method with int arguments |
| `noirbox platforms` | shows the layers and the state of each platform |
| `noirbox --version`, `-v` | shows the version |
| `noirbox --help`, `-h` | shows the usage |

Exit codes: `0` for success, `1` when `audit` finds an error or a file can't be read, `2` for a wrong command.

An ELF file on its own is audited as a program for Linux, so an Android library reports that it needs Bionic. Audit the APK to check it for Android.

## License

Apache License 2.0. Copyright 2026 Nolygon / Khoa D. Vo
