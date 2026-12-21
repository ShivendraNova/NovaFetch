# Third-party software

NovaFetch is distributed under the included [GNU GPL v3](LICENSE). It includes work by the YTDLnis contributors and third-party projects. Copyright notices and licenses continue to apply to their respective components.

## Android dependencies

The release assets include `DEPENDENCIES.json`, with the resolved Maven artifact versions, artifact hashes and license declarations, and `ThirdPartyNotices.zip`, with notices extracted from the resolved artifacts and bundled runtime. Maven coordinates are retained so the matching source artifacts can be obtained from their original repositories.

## Bundled media runtime

The fdroid variant uses these GPL-3.0 wrapper artifacts from [YTDLnis Packages](https://github.com/deniscerri/ytdlnis-packages/tree/6aa377f34208786a46460c218ca9e2a7be335f5d).

| Artifact | Version | Source and build information |
| --- | --- | --- |
| Python wrapper | 3.14.10-1 | [Wrapper](https://github.com/deniscerri/ytdlnis-packages/tree/6aa377f34208786a46460c218ca9e2a7be335f5d/python_library), [CPython](https://github.com/python/cpython), [runtime build script](https://github.com/deniscerri/ytdlnis-packages/blob/6aa377f34208786a46460c218ca9e2a7be335f5d/scripts/build_python.sh) |
| FFmpeg wrapper | 9.0.2-1 | [Wrapper](https://github.com/deniscerri/ytdlnis-packages/tree/6aa377f34208786a46460c218ca9e2a7be335f5d/ffmpeg_library), [FFmpeg](https://git.ffmpeg.org/ffmpeg.git), [runtime build script](https://github.com/deniscerri/ytdlnis-packages/blob/6aa377f34208786a46460c218ca9e2a7be335f5d/scripts/build_ffmpeg.sh) |
| Bash wrapper | 1.0.1 | [Wrapper](https://github.com/deniscerri/ytdlnis-packages/tree/6aa377f34208786a46460c218ca9e2a7be335f5d/bash_library), [GNU Bash](https://www.gnu.org/software/bash/) |
| aria2c wrapper | 3.1.0 | [Wrapper](https://github.com/deniscerri/ytdlnis-packages/tree/6aa377f34208786a46460c218ca9e2a7be335f5d/aria2c_library), [aria2-next 3.1.0](https://github.com/AnInsomniacy/aria2-next/tree/v3.1.0), [runtime build script](https://github.com/deniscerri/ytdlnis-packages/blob/6aa377f34208786a46460c218ca9e2a7be335f5d/scripts/build_aria2.sh) |

The package build scripts use the [Termux source recipes and patches](https://github.com/termux/termux-packages). Python runtime packages retain their embedded notices. The separate notices archive also includes the bundled JetBrains Mono font license.

## Dependency checks for 1.9.1.4

Commons IO is updated to 2.22.0, Commons Compress to 1.28.0 and Guava to 33.7.2-android. The release includes the OSV query result for resolved Maven artifacts and the arm64 Python package metadata. This check covers reported package-version advisories and does not establish vulnerability coverage for every bundled native library.
