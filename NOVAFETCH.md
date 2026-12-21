# NovaFetch 1.9.1.3 | Android test build

NovaFetch is an independent modification of [YTDLnis](https://github.com/deniscerri/ytdlnis/tree/7465fddfe325fad9904bdcf2ae0d6a0cdc8a8396) under the upstream GNU GPL. The original license and contributor history remain in this checkout. This fork is not an official upstream build. The upstream distribution links do not apply to NovaFetch.

## Changes on 2026-12-21

- New app ID, launcher artwork, default download directory, light and dark palettes, welcome page, navigation and an empty-state search action.
- The download sheet ignores detached focus targets during video tab changes and resizing. This fixes a reproduced MP4 crash on Android 16.
- Home collectors and the back callback use the view lifecycle. A missing first result no longer causes a forced unwrap during load transitions.
- File opening uses the provider MIME type when available, URI path fallback and read permission. Notification actions are omitted when no URI can be shared.
- Metadata assignment restores the leading regex anchor expected by the normalizer. Terminal summaries explicitly omit long logs.
- Release builds no longer fall back to a debug identity. The fdroid variant avoids the upstream GitHub application updater. Existing language resources, runtime plugins, backup format and integration package names remain compatible where possible.

## Rebuild on Windows

Use JDK 21, Android SDK 36, Build Tools 35.0.0 and the included Gradle 8.13 wrapper. Create an untracked local.properties containing the SDK location with forward slashes. Set JAVA_HOME and ANDROID_HOME. The first build needs internet access.

```powershell
.\gradlew.bat :app:testFdroidReleaseUnitTest :app:assembleFdroidRelease --max-workers=4
python -B -m unittest discover -s app/src/test/python
.\scripts\Sign-NovaTest.ps1 -Destination ..\FreshTestOutput
```

Stop on any failed command. The signing step requires the original owner's Windows profile, the approved test keystore and DPAPI record. The script only accepts the pinned test fingerprint. Keep the original encrypted keystore and its recovery credentials in private owner-controlled storage. A DPAPI record is tied to the Windows profile. A source archive alone cannot recover the signing identity. Retain the matching R8 mapping separately.

## Testing scope

Use the universal APK or the matching architecture-specific APK. Android 7.0 or higher is required. The package is io.github.shivendranova.novafetch. Existing YTDLnis data is not automatically imported. Use only media you have permission to download. Treat URLs, logs, cookies and backups as private. Test credentials are unnecessary for onboarding.

This is a local testing build. No production release or public distribution is intended. Review third-party runtime licenses, corresponding source obligations and device compatibility before redistribution. Native runtime libraries and yt-dlp plugins are inherited third-party components. Changes to upstream Android behavior use the approved limited Kotlin exception. No separate first-party native service is added.
