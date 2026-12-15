# Patches for the submodules

These fixes live inside submodules that point to the upstream repositories (LAV Filters / FFmpeg, sanear),
so they are kept here as patch files.
`local-build\build_installer.cmd` applies them automatically (a patch that is already applied is skipped).

| Patch | Applies to | Why |
|---|---|---|
| `ffmpeg-x86-mathops.patch` | `src\thirdparty\LAVFilters\src\ffmpeg` | Backport of the upstream FFmpeg fix "avcodec/x86/mathops: clip constants used with shift instructions within inline assembly". binutils newer than 2.41 rejects the original inline assembly. |
| `qsdecoder-ptchar.patch` | `src\thirdparty\LAVFilters\src\qsdecoder` | Removes `#define PTCHAR TCHAR*`. The Windows 10 SDK's `tchar.h` declares the `PTCHAR` type itself and the macro breaks that declaration. |
| `sanear-seek-clock.patch` | `src\thirdparty\sanear\sanear` | Internal Audio Renderer: under Wine the video froze after every seek for as long as the file had been playing before it, because the clock was set back by that time. |

To apply them by hand:

```bat
git -C src\thirdparty\LAVFilters\src\ffmpeg apply ..\..\..\..\..\local-build\patches\ffmpeg-x86-mathops.patch
git -C src\thirdparty\LAVFilters\src\qsdecoder apply ..\..\..\..\..\local-build\patches\qsdecoder-ptchar.patch
git -C src\thirdparty\sanear\sanear apply ..\..\..\..\local-build\patches\sanear-seek-clock.patch
```
