# Better MPC-HC

**Better MPC-HC** is an unofficial, modified build of
[Media Player Classic - Home Cinema (MPC-HC)](https://github.com/mpc-hc/mpc-hc) 1.7.13 for 64-bit Windows,
also available for Linux as a self-contained AppImage. It keeps everything MPC-HC is known for (a light, fast, ad-free player with a huge format support)
and adds a **Skip Intro / Skip Outro button** and **volume above 100%, the way VLC does it**.

> Better MPC-HC is not affiliated with or endorsed by the MPC-HC Team.
> It is a community modification of their work, released under the same license (GPLv3).

- [Download](#download)
- [What is Better MPC-HC?](#what-is-better-mpc-hc)
- [New features](#new-features)
- [Differences from MPC-HC 1.7.13](#differences-from-mpc-hc-1713)
- [Known limitations and tips](#known-limitations-and-tips)
- [Building from source](#building-from-source)
- [Credits](#credits)
- [License](#license)


## Download

From the [latest release](https://github.com/PPtechk/Better-MPC-HC/releases/latest):

| System | File |
|---|---|
| Windows 10/11, 64-bit | `Better-MPC-HC.2.2.3.x64.exe` (installer) |
| Linux, 64-bit (x86_64) | `Better-MPC-HC-2.2.1-x86_64.AppImage`, from [release 2.2.1](https://github.com/PPtechk/Better-MPC-HC/releases/tag/2.2.1) (without the 2.2.3 changes) |

### Windows

Run the installer.

- **System requirements:** 64-bit Windows 10 or 11 (older versions are not tested), a CPU with SSE2.
- **The installer is not code-signed.** Windows SmartScreen may warn about it:
  click *More info* → *Run anyway*.
- **Settings are shared with MPC-HC.** Better MPC-HC uses the same settings location
  (`HKCU\Software\MPC-HC\MPC-HC`), so your existing MPC-HC settings, shortcuts and filter configuration
  are kept.
- **It replaces an installed MPC-HC x64.** The installer uses the same installer ID as the official
  MPC-HC x64 installer, so it upgrades an existing MPC-HC x64 installation in place instead of installing
  next to it. The program file is `Better-MPC-HC64.exe`, the old `mpc-hc64.exe` is removed. After such an
  upgrade, set the file associations again in *Options → Player → Formats*. Uninstall it from
  *Settings → Apps* like any other program.

### Linux

The AppImage contains the Windows build together with a portable [Wine](https://www.winehq.org), so
Wine doesn't have to be installed. What an AppImage does need is **FUSE 2**, and the recent
distributions ship only FUSE 3, so add it once if it's missing: `sudo apt install libfuse2t64`
(Ubuntu 24.04 and newer, Debian 13 and newer), `libfuse2` on the older ones, `fuse-libs` on Fedora,
`fuse2` on Arch. Then make the AppImage executable (file manager: *Properties → Permissions → Allow
executing file as program*, or `chmod +x Better-MPC-HC-*-x86_64.AppImage`) and double-click it. On the
first start it adds Better MPC-HC to the application menu and to *Open With* for video and audio files.
If it doesn't start, run it from a terminal to see the reason; without FUSE it still runs with
`./Better-MPC-HC-*-x86_64.AppImage --appimage-extract-and-run`.
Details, removal and the differences from the Windows version: [linux/README.md](linux/README.md).


## What is Better MPC-HC?

MPC-HC is a free and open-source video and audio player for Windows. It started as
[Media Player Classic](https://sourceforge.net/projects/guliverkli/) by Gabest (Guliverkli project),
was continued by the MPC-HC Team and contributors, and its last official release, 1.7.13, was published
in July 2017. After that the official project was discontinued and its repository archived.

Better MPC-HC is based on the MPC-HC 1.7.13 source code. On top of it, it adds:

1. a button to skip intros and outros,
2. volume up to 200% with the keyboard and the mouse wheel,
3. a build setup that works with today's development tools,
4. its own name and version number (2.2.3), so it is not mixed up with the official MPC-HC.

Everything else works like in MPC-HC 1.7.13: the internal LAV Filters (0.70.2), the video renderers
(EVR-CP, madVR support, ...), subtitles, shaders, color management, the web interface, the 42 translations
and all the options.


## New features

### Skip Intro / Skip Outro button

While the playback position is inside an intro or an outro, a **Skip** button appears in the bottom right
corner of the video. Click it, or press **Enter**, to jump to the end of that part.

**How intros and outros are found.** Better MPC-HC reads the chapter names of the file (MKV, MP4 and
other formats with chapters). A chapter is an intro or an outro when its name contains one of these
words: `intro`, `opening`, `op`, `outro`, `ending`, `ed`, `credits`.

- Only whole words count, case-insensitively, so `OP`, `Opening 2` or `End Credits` match, but
  `Opera`, `Edward` or `Development` don't.
- Numbered variants like `OP1` or `ED02` match too.
- The part lasts from the start of that chapter to the start of the next chapter (or to the end of the file).

**Chapters without names ("Chapter 2").** Many releases have real chapter marks but call them `Chapter 1`,
`Chapter 2`, and so on. For Matroska files (`.mkv`, `.webm`, `.mka`, `.mk3d`) Better MPC-HC then looks at
the other episodes in the same folder:

- A chapter of 60 to 130 seconds is an intro candidate if it starts in the first 40% of the file, and an
  outro candidate if it starts in the second half. The opening and the ending of a series are
  usually such chapters (about 1.5 minutes), at the same place of the chapter list in the episodes.
- The place that most episodes agree on wins: at least 60% of the comparable episodes (similar length, with
  chapters) must have a candidate there, and there must be at least 3 such files including the current one.
  The chapter of the current file on that place must also be within 20 seconds of the median length
  of the others.
- The chapter names win: if the names already show an intro (or an outro) in the file, this method adds
  no other intro (or outro).
- The folder is read in the background when a file opens (only the headers, a few kilobytes per file, at most
  the 60 files around the current one), so the button can appear a moment after the file starts. The chapter
  tables are remembered while the player runs.
- Files in other containers (MP4, AVI, ...), files played from a URL, a lone file in its folder and series
  without such chapters don't get a button this way.
- In a test with 49 Sword Art Online episodes (all chapters called `Chapter N`) the intro was found in 45
  of them (always the 2nd chapter) and the outro in 43 (always the 5th); in the others the file has no such
  chapter. On 37 episodes with real chapter names the method pointed at the same chapter as the names in
  every case it found something.

**No usable chapters: the audio.** When neither the chapter names nor the chapter layout show the intro or
the outro (files without chapters, other containers, special episodes), Better MPC-HC listens for them: the
opening and the ending song is the same in every episode, so the part of the audio that the other episodes
in the folder also have is the intro or the outro.

- Only what is still missing is looked for: if the chapters show the intro, only the outro is analysed.
- The first 40% of the file (at most 10 minutes) is searched for the intro, the last 40% (at most 6 minutes)
  for the outro. The audio is turned into a fingerprint (energy changes of 33 frequency bands, 10.8 times
  per second) and compared with the same part of the neighbouring episodes (the next and the previous one
  in name order first, at most 4 comparable files of 60%-160% of the length).
- A common part of 15 seconds to 4 minutes counts. It must be found in 2 other episodes (or in the only
  other one, if there is just one), and where it ends must agree within 6 seconds. The skip goes to the
  earliest of these ends, so it never jumps into the episode.
- The audio is decoded with the FFmpeg libraries of the internal LAV Filters, on a background thread with
  low CPU and disk priority. The first episode of a series takes about 15-30 seconds (the button appears
  after that), the next ones only need the new neighbour. The fingerprints are kept in
  `%LOCALAPPDATA%\MPC-HC\SkipAudioCache` (about 40 KB per episode, the oldest go above 4000 files), or in
  the program folder when the settings are stored in an `.ini` file.
- In a test with 86 episodes (Sword Art Online S1-S2, Yuru Camp S1-S3) every intro and outro shown by the
  named chapters of Yuru Camp was found (68 of 68); the end was 0-2 seconds before the chapter end in most
  cases and at most 6 seconds before it. In Sword Art Online, whose chapter marks are 4-12 seconds off,
  the audio ends where the episode title card and the next-episode card start. In a folder of unrelated
  specials (different lengths, each with its own song) nothing was found, as it should be.

**Order.** The chapter names come first, then the chapter layout, then the audio. A later method only adds
a part of a kind (intro or outro) the earlier ones didn't find.

**Where the button is.** It stays inside the bottom eighth of the video, on the right. In fullscreen, and
whenever the controls hide automatically, it is placed just above the area that brings back the hidden
toolbar. So you can move the mouse onto the button without making the toolbar pop up and the button jump
away.

**Details:**
- After a skip, the button doesn't come back for that part unless you seek back into it.
- Enter keeps its meaning if you assigned plain Enter to a command yourself. Alt+Enter, Ctrl+Enter and
  Shift+Enter are not affected.
- The button is not shown in Direct3D exclusive fullscreen mode or in madVR's exclusive mode, because
  nothing can be drawn over the video there. It is only shown when playing files (not DVDs or TV capture).
- To turn the button off, set the DWORD value `ShowSkipButton` to `0` under
  `HKCU\Software\MPC-HC\MPC-HC\Settings` (there is no options page entry yet).
- To turn off only the detection by chapter layout (names still work), set the DWORD value
  `SkipByChapterStructure` to `0` at the same place. `SkipByAudio` set to `0` turns off the audio analysis.

### Set as default player

*File → Set as Default Player* (Hungarian: *Fájl → Beállítás alapértelmezett*), just above *Exit*, helps to
make Better MPC-HC the player that opens your video and audio files:

1. It registers Better MPC-HC for every file type in *Options → Player → Formats* (video, audio and
   playlists), so Windows offers it for all of them. This needs administrator rights, Windows asks for them.
2. It opens the page of Better MPC-HC in *Settings → Apps → Default apps* (Windows 10 and 11), which lists
   only the file types it can play.

Windows 10 and 11 don't let a program make itself the default app: the choice is protected and must be
made by the user in Settings, one file type at a time (only web browsers get a one-click button there).
Better MPC-HC doesn't work around this protection.

The installer asks the same question (*Yes* / *No*) after the tasks and remembers the answer for the next
upgrade. When Better MPC-HC is uninstalled, its file type registrations are removed. The registration
alone can also be run with the `/setdefault` command line switch (as administrator).

### Volume above 100% (like VLC)

In VLC the volume keys go above 100%, up to 200%. Better MPC-HC now does the same:

- **Up arrow** or **mouse wheel up** at 100% keeps increasing the volume up to **200%**, in steps of the
  volume step setting (5% by default). The on-screen message shows the real value, for example `Vol: 135%`.
- **Down arrow** or **mouse wheel down** first brings the volume back to 100%, then lowers it as usual.
- The volume slider stays at 100%; the part above it is the *Boost* of MPC-HC's internal audio switcher
  (*Options → Internal Filters → Audio Switcher*). That's why it needs the built-in audio switcher to be
  enabled (it is, by default), and why it doesn't work while the sound is muted.
- The boost is saved like the regular Boost setting, so it is still active after a restart.
- Above 100% the audio is amplified, so very loud passages may distort.

The behaviour follows VLC; the implementation is new, no VLC code is used.

### New name and version

The program shows **Better MPC-HC** everywhere you see a name: title bar, About box, tray icon, the
Explorer context menu (*Play with Better MPC-HC*, *Add to Better MPC-HC Playlist*), messages in all
42 languages, file properties, the installer, the install folder (`C:\Program Files\Better MPC-HC`),
Start menu and desktop shortcuts. The program file is `Better-MPC-HC64.exe` (its optional settings file
in portable mode is `Better-MPC-HC64.ini`). The version is **2.2.3**.

Intentionally unchanged, so that existing setups keep working:
- the settings location (`HKCU\Software\MPC-HC\MPC-HC`),
- the window class used by remote controls and other programs,
- the installer ID (see [Download](#download)),
- references to the original project: the copyright notice, the translation credits, the link to
  mpc-hc.org and the messages of the original update checker.

### Modern build setup

MPC-HC 1.7.13 needs Visual Studio 2015, old Windows SDKs and a 2017 MinGW toolchain that can't be
installed any more. Better MPC-HC builds with the Visual Studio 2019 Build Tools (v140 toolset), the
Windows 10 SDK and MSYS2 (GCC 16). The changes needed for that are in [`local-build`](local-build/README.md):
build scripts, two small source patches for FFmpeg and the QuickSync decoder, and the MinGW runtime DLLs
(`zlib1.dll`, `libiconv-2.dll`, `libwinpthread-1.dll`) that the newer FFmpeg build needs next to the
LAV filters.


## Differences from MPC-HC 1.7.13

| | MPC-HC 1.7.13 | Better MPC-HC 2.2.3 |
|---|---|---|
| Skip Intro / Skip Outro | — | Button based on chapter names, the chapter layout of the episodes in the folder (MKV), or the audio they share; click or Enter |
| Volume with keys / mouse wheel | Up to 100% | Up to 200% (audio switcher boost) |
| Default player | Options → Formats | Also *File → Set as Default Player* and a question in the installer |
| Name shown | MPC-HC | Better MPC-HC |
| Version | 1.7.13 | 2.2.3 |
| Published builds | Windows 32-bit and 64-bit | Windows 64-bit, Linux x86_64 (AppImage with Wine) |
| Windows versions | XP SP3 – 10 | Windows 10 and 11 (no XP support) |
| Compiler | Visual Studio 2015 (v140_xp), Windows 8.1 SDK | VS 2019 Build Tools (v140), Windows 10 SDK 10.0.19041 |
| FFmpeg compiler | GCC 7 (MinGW-w64) | GCC 16 (MSYS2 MinGW-w64) |
| Internal LAV Filters | 0.70.2 | 0.70.2 (unchanged) |
| Program file | `mpc-hc64.exe` | `Better-MPC-HC64.exe` |
| Settings location | `HKCU\Software\MPC-HC\MPC-HC` | Same |


## Known limitations and tips

- **AV1 and other newer formats.** The internal LAV Filters 0.70.2 (FFmpeg 3.3, 2017) can't decode AV1
  and other codecs released after 2017. Install a current standalone
  [LAV Filters](https://github.com/Nevcairiel/LAVFilters/releases) release (for example 0.83), then in
  Better MPC-HC open *Options → External Filters → Add Filter...*, add *LAV Splitter Source*,
  *LAV Splitter*, *LAV Video Decoder* and *LAV Audio Decoder*, and set each of them to *Prefer*.
- **Update check.** The built-in update checker still asks the original MPC-HC website, so it never
  reports Better MPC-HC updates. Check this repository's releases instead, and you can turn the check off
  in *Options → Miscellaneous*.
- **Crash reporter.** The crash reporting component is the one of the original project.
- **No options page entry** for the Skip button yet, see above for the registry value.


## Building from source

```bat
git -c core.longpaths=true -c url.https://gitea.1f0.de/LAV/.insteadOf=git://git.1f0.de/ -c url.https://code.videolan.org/videolan/.insteadOf=git://git.videolan.org/ clone --recurse-submodules https://github.com/PPtechk/Better-MPC-HC.git
cd Better-MPC-HC
local-build\build_installer.cmd
```

The `-c url...` options are needed because some LAV Filters submodules moved since 2017.
The installer is created as `bin\Better-MPC-HC.2.2.3.x64.exe`. The required tools and the one-time setup
are described in [`local-build/README.md`](local-build/README.md); the original MPC-HC instructions are in
[`docs/Compilation.md`](docs/Compilation.md).

### Changed source files

Compared to the `1.7.13` tag of MPC-HC:

- Skip button: `src/mpc-hc/SkipButton.*`, `SkipSegmentManager.*`, `SkipSegmentProvider.*`,
  `SkipStructureProvider.*`, `SkipChapterStructure.*`, `MatroskaChapterReader.*`, `SkipAudioProvider.*`,
  `SkipAudioFingerprint.*`, `SkipAudioDecoder.*` (new);
  `MainFrm.*`, `AppSettings.*`, `SettingsDefines.h`, `mpc-hc.vcxproj(.filters)`
- Set as default player: `src/mpc-hc/FileAssoc.*`, `MainFrm.*`, `mplayerc.cpp`, `AppSettings.*`,
  `resource.h`, `mpc-hc.rc`, `mpcresources/PO/*`, `distrib/mpc-hc_setup.iss`, `distrib/custom_messages*.iss`
- Volume above 100%: `src/mpc-hc/MainFrm.*`, `PlayerToolBar.cpp`
- Name and version: `include/version.h`, `src/mpc-hc/res/*.rc2`, `res/mpc-hc.exe.manifest.conf`,
  `mpc-hc.rc`, `mpcresources/PO/*`, `mpcresources/cfg/*`, `mpcresources/TranslationDataRC.py`,
  `mpciconlib/mpciconlib.rc`, `AboutDlg.cpp`, `MainFrm.cpp`, `Translations.cpp`, `LcdSupport.cpp`,
  `CrashReporter.cpp`, `mplayerc.cpp` (keeps the settings key independent of the name), `distrib/*.iss`
- Program file name: `src/mpc-hc/mpc-hc.vcxproj`, `CrashReporterDialog/CrashReporterDialog.cpp`,
  `src/MPCTestAPI/MPCTestAPIDlg.cpp`, `build.bat`, `distrib/mpc-hc_setup.iss`
- Build: `local-build/`, `Directory.Build.rsp`, `.gitignore`
- Linux AppImage: `linux/` (launcher, build and test scripts), `.github/workflows/linux-appimage.yml`
  (builds the AppImage from a release installer and tests it on a virtual display)


## Credits

**Better MPC-HC** – idea, testing and releases by [PPtechk](https://github.com/PPtechk); the code changes
were written with the help of Claude Code, Anthropic's AI coding assistant.

Better MPC-HC exists thanks to the work of many people:

- **[MPC-HC](https://github.com/mpc-hc/mpc-hc)** – the MPC-HC Team and all contributors and translators,
  see [docs/Authors.txt](docs/Authors.txt). Website: [mpc-hc.org](https://mpc-hc.org/).
- **Media Player Classic** – the original player by **Gabest**
  ([Guliverkli project](https://sourceforge.net/projects/guliverkli/)), including VSFilter (DirectVobSub).
- **[LAV Filters](https://github.com/Nevcairiel/LAVFilters)** by Hendrik Leppkes (Nevcairiel) – the
  internal splitter and decoders.
- **[FFmpeg](https://ffmpeg.org/)** – the codecs behind LAV Filters.
- **[VLC media player](https://www.videolan.org/vlc/)** by VideoLAN – the model for the volume above 100%
  behaviour (no VLC code is used).
- Third-party libraries in [`src/thirdparty`](src/thirdparty) (versions in
  [`versions.txt`](src/thirdparty/versions.txt)), each under its own license:
  [libbs2b](http://bs2b.sourceforge.net/),
  [Little CMS](https://www.littlecms.com/),
  [MediaInfoLib and ZenLib](https://mediaarea.net/) by MediaArea,
  [MinHook](https://github.com/TsudaKageyu/minhook),
  [NanoSVG](https://github.com/memononen/nanosvg),
  [RapidJSON](https://github.com/Tencent/rapidjson),
  [RARFileSource](https://github.com/mpc-hc/rarfilesource),
  [sanear](https://github.com/alexmarsev/sanear),
  [SoundTouch](https://www.surina.net/soundtouch/),
  [soxr](https://sourceforge.net/projects/soxr/),
  [TinyXML-2](https://github.com/leethomason/tinyxml2),
  [UnRAR](https://www.rarlab.com/),
  [VirtualDub](https://www.virtualdub.org/),
  [XmlRpc4Win](https://github.com/drtimcooper/XmlRpc4Win),
  zita-resampler, ResizableLib, TreePropSheet, CSizingControlBar and [zlib](https://zlib.net/).
- Build tools: [Inno Setup](https://jrsoftware.org/isinfo.php) by Jordan Russell and Martijn Laan,
  [MSYS2](https://www.msys2.org/), Microsoft Visual Studio Build Tools.
- Linux version: [Wine](https://www.winehq.org/) (LGPL) in the portable build by
  [Kron4ek](https://github.com/Kron4ek/Wine-Builds), packed with [AppImage](https://appimage.org/)
  tools, see [linux/THIRD-PARTY.txt](linux/THIRD-PARTY.txt).

Looking for an actively developed MPC-HC? The [MPC-HC fork by clsid2](https://github.com/clsid2/mpc-hc)
continues the original project with regular updates.


## License

Better MPC-HC is a modified version of MPC-HC and is licensed under the
[GNU General Public License v3](COPYING.txt), like MPC-HC itself. The source code of all changes is in this
repository. The third-party components keep their own licenses, see their folders in `src/thirdparty`.
