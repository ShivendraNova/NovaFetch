param([Parameter(Mandatory)][string]$Destination)
$ErrorActionPreference = 'Stop'
$tools = Join-Path $env:ANDROID_HOME 'build-tools/35.0.0'
$keyDir = Join-Path $env:LOCALAPPDATA 'NovaFetch/Signing-Test'
$fingerprint = '7fcfde13baa1458698cbd6839757ebbffe95aa6fcb31233fc7e55327f7dd2a46'
$inputDir = Join-Path $PSScriptRoot '../app/build/outputs/apk/fdroid/release'
$artifacts = @(Get-ChildItem -LiteralPath $inputDir -Filter '*.apk')
if ($artifacts.Count -ne 5) { throw 'Expected one universal APK and four ABI builds.' }
if (Test-Path $Destination) { throw 'Use a new output folder.' }
$dest = New-Item -ItemType Directory -Path $Destination
Add-Type -AssemblyName System.IO.Compression.FileSystem
$abis = @('arm64-v8a','armeabi-v7a','x86','x86_64')
foreach ($abi in @('universal') + $abis) {
    $source = @($artifacts | Where-Object { $_.Name -like "*-$abi-release*" })
    if ($source.Count -ne 1) { throw "Unexpected inputs for $abi" }
    $sourcePath = $source[0].FullName
    $info = & "$tools/aapt.exe" dump badging $sourcePath
    if ($LASTEXITCODE -or $info -match 'application-debuggable' -or !($info -match "^package: name='io.github.shivendranova.novafetch' .*versionName='1.9.1.3'")) { throw "Invalid build $abi" }
    $archive = [IO.Compression.ZipFile]::OpenRead($sourcePath)
    try {
        $names = $archive.Entries.FullName
        if ($names -match '\.(p12|jks|keystore|dpapi|pdb|kt|java)$|(^|/)(local.properties|keystore.properties|mapping.txt|\.env)$') { throw 'Unexpected release entry' }
        $expected = if ($abi -eq 'universal') { $abis } else { @($abi) }
        foreach ($arch in $expected) {
            foreach ($lib in 'libffmpeg.so','libpython.so','libaria2c.so','libbash.so') {
                if ($names -notcontains "lib/$arch/$lib") { throw "Missing $arch/$lib" }
            }
        }
    } finally { $archive.Dispose() }
    $out = Join-Path $dest.FullName "NovaFetch-1.9.1.3-TEST-$abi.apk"
    $secret = Get-Content -Raw "$keyDir/secret.dpapi" | ForEach-Object { ConvertTo-SecureString $_.Trim() }
    try {
        $env:NOVA_STORE = [Net.NetworkCredential]::new('', $secret).Password
        & "$tools/apksigner.bat" sign --ks "$keyDir/testing.p12" --ks-key-alias novafetch-test --ks-pass env:NOVA_STORE --v4-signing-enabled false --out $out $sourcePath
        if ($LASTEXITCODE) { throw 'Signing failed' }
    } finally { Remove-Item Env:NOVA_STORE -ErrorAction SilentlyContinue; $secret.Dispose() }
    $result = & "$tools/apksigner.bat" verify --verbose --print-certs $out
    if ($LASTEXITCODE -or !($result -match "Signer #1 certificate SHA-256 digest: $fingerprint") -or !($result -match '^Number of signers: 1$') -or !($result -match 'Verified using v2 scheme .*: true')) { throw 'Invalid signature' }
    & "$tools/zipalign.exe" -c 4 $out
    if ($LASTEXITCODE) { throw 'Alignment failed' }
    $result | Set-Content "$out.verify.txt" -Encoding ascii
    $hash = (Get-FileHash $out -Algorithm SHA256).Hash
    "$hash  $([IO.Path]::GetFileName($out))" | Add-Content "$Destination/SHA256SUMS.txt" -Encoding ascii
}
