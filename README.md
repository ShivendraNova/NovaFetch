![NovaFetch — Video and audio for Android](docs/novafetch/midnight.svg)

# NovaFetch

Save a video, keep just the audio, or queue a playlist. Paste a link, choose a stream and check the destination before you download. NovaFetch uses [yt-dlp](https://github.com/yt-dlp/yt-dlp) for extraction and FFmpeg for media processing.

[![Download APK](https://img.shields.io/badge/Download-Universal%20APK-13B8CF?style=for-the-badge&logo=android&logoColor=white)](https://github.com/ShivendraNova/NovaFetch/releases/download/v1.9.1.5-test.1/NovaFetch-1.9.1.5-TEST-universal.apk)

**[Other APK variants](https://github.com/ShivendraNova/NovaFetch/releases/latest)** · **Android 7+** · **Light and dark themes** · **[Build from source](#build-from-source)** · **[Changes](NOVAFETCH.md)**

## Inside the app

The Midnight Glass palette brings Archive’s dark surfaces and cyan accents to the blue theme in dark mode.

<p align="center">
  <img src="docs/novafetch/Welcome.png" width="31%" alt="NovaFetch welcome screen with setup and restore actions">
  <img src="docs/novafetch/Home.png" width="31%" alt="Home screen with link search and Find media">
  <img src="docs/novafetch/Audio.png" width="31%" alt="Audio format, metadata and destination choices">
</p>

## Choose your output

| Goal | Options |
| --- | --- |
| Keep the source quality | Leave the container on automatic and select an available stream |
| Save video | MP4, WebM, MKV, MOV, AVI, FLV |
| Make an animation | GIF |
| Save audio | MP3, M4A, AAC, ALAC, FLAC, Opus, WAV, Vorbis |

These are [output choices](app/src/main/res/values/arrays.xml). Availability depends on the source, extractor, codec and device. Converting to lossless audio cannot recover detail lost in the original. Protected streams and unsupported websites may fail. Only save media you have permission to download.

## From link to library

1. Open **Find media** and paste a link or search by name.
2. Select **Audio** or **Video**, review quality and choose a folder.
3. Tap **Download**. Follow progress in **Queue** and open saved items in **Downloads**.

<p align="center">
  <img src="docs/novafetch/Dark.png" width="31%" alt="Media result in the midnight theme">
  <img src="docs/novafetch/Video.png" width="31%" alt="MP4 video quality and format selection">
  <img src="docs/novafetch/Library.png" width="31%" alt="Download history with the test media">
</p>

## Verification

All six screenshots show NovaFetch 1.9.1.5 on Android 15. The emulator downloaded an eight-second MP4 from a local HTTP server. FFmpeg decoded the saved file without errors. Version 1.9.1.3 downloaded MP4 (H.264 and AAC), WebM (VP9 and Opus) and MP3 from a local HTTP server. All three files decoded successfully. A local WAV download opened in Android AudioPreview and preserved all 88,200 PCM samples. A total of 26 JVM and 14 Python tests passed. The test suite covers metadata, package versions, lyrics and media sections. Live service compatibility varies.

## Build from source

Testing APKs and matching source are published under Releases. Choose one APK for your device and read the release notes before installation. Use JDK 21, Android SDK 36 and Build Tools 35.0.0. Create an untracked `local.properties` with `sdk.dir` pointing to the SDK.

```sh
./gradlew :app:assembleFdroidDebug
./gradlew :app:testFdroidReleaseUnitTest
python -B -m unittest discover -s app/src/test/python
```

On Windows use `gradlew.bat`. The package ID is `io.github.shivendranova.novafetch`. It installs independently of the upstream app. Use your own signing identity for local releases.

## Origin and license

NovaFetch is an independent derivative of [YTDLnis by deniscerri and contributors](https://github.com/deniscerri/ytdlnis/tree/7465fddfe325fad9904bdcf2ae0d6a0cdc8a8396). It retains the original source history and [GNU GPL v3 license](LICENSE). Thanks to the upstream contributors, yt-dlp, FFmpeg, NewPipe, Termux and the Android media tooling community.
