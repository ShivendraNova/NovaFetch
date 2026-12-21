param(
    [Parameter(Mandatory)][string]$Artifacts,
    [Parameter(Mandatory)][string]$Commit,
    [string]$GitHubCli = 'gh'
)
$ErrorActionPreference = 'Stop'
$repository = 'ShivendraNova/NovaFetch'
$tag = 'v1.9.1.4-test.1'
$directory = (Resolve-Path -LiteralPath $Artifacts).Path
$notes = Join-Path $PSScriptRoot '../docs/releases/v1.9.1.4-test.1.md'
if ($Commit -notmatch '^[a-f0-9]{40}$') { throw 'Use a full source commit SHA.' }
$names = @(
    'NovaFetch-1.9.1.4-TEST-universal.apk',
    'NovaFetch-1.9.1.4-TEST-arm64-v8a.apk',
    'NovaFetch-1.9.1.4-TEST-armeabi-v7a.apk',
    'NovaFetch-1.9.1.4-TEST-x86.apk',
    'NovaFetch-1.9.1.4-TEST-x86_64.apk',
    'NovaFetch-1.9.1.4-source.zip',
    'ThirdPartyNotices.zip', 'DEPENDENCIES.json', 'DEPENDENCY-CHECK.json',
    'TEST-REPORT.md', 'SHA256SUMS.txt'
)
$hashes = @{}
foreach ($line in Get-Content -LiteralPath (Join-Path $directory 'SHA256SUMS.txt')) {
    if ($line -notmatch '^([A-Fa-f0-9]{64})  ([A-Za-z0-9_.-]+)$') { throw 'Invalid checksum record.' }
    $hashes[$Matches[2]] = $Matches[1].ToLowerInvariant()
}
foreach ($name in $names) {
    $file = Join-Path $directory $name
    if (!(Test-Path -LiteralPath $file -PathType Leaf)) { throw "Missing asset $name" }
    if ($name -ne 'SHA256SUMS.txt' -and (!$hashes.ContainsKey($name) -or
            (Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash.ToLowerInvariant() -ne $hashes[$name])) {
        throw "Checksum mismatch for $name"
    }
}
& $GitHubCli auth status --hostname github.com
if ($LASTEXITCODE) { throw 'Authorize GitHub CLI before publishing.' }
$current = & $GitHubCli api "repos/$repository/commits/$Commit" --jq .sha
if ($LASTEXITCODE -or $current -ne $Commit) { throw 'Source commit is unavailable on GitHub.' }
$view = & $GitHubCli release view $tag --repo $repository --json isDraft,databaseId 2>$null
if ($LASTEXITCODE) {
    & $GitHubCli release create $tag --repo $repository --target $Commit --draft --prerelease --latest=false --title 'NovaFetch 1.9.1.4 - Testing pre-release' --notes-file $notes
    if ($LASTEXITCODE) { throw 'Could not create the release draft.' }
    $view = & $GitHubCli release view $tag --repo $repository --json isDraft,databaseId
    if ($LASTEXITCODE) { throw 'Could not read the release draft.' }
}
$release = ($view -join "`n") | ConvertFrom-Json
$id = $release.databaseId
$remote = @((& $GitHubCli api "repos/$repository/releases/$id/assets?per_page=100" | ConvertFrom-Json))
if ($LASTEXITCODE) { throw 'Could not inspect existing assets.' }
foreach ($name in $names) {
    $asset = $remote | Where-Object name -eq $name
    if (!$asset) {
        if (!$release.isDraft) { throw 'Published release has missing assets. Review it manually.' }
        & $GitHubCli release upload $tag (Join-Path $directory $name) --repo $repository
        if ($LASTEXITCODE) { throw "Upload failed for $name. The release remains a draft." }
    }
}
$remote = @((& $GitHubCli api "repos/$repository/releases/$id/assets?per_page=100" | ConvertFrom-Json))
if ($LASTEXITCODE) { throw 'Could not verify uploaded assets.' }
foreach ($name in $names) {
    $asset = $remote | Where-Object name -eq $name
    $file = Get-Item -LiteralPath (Join-Path $directory $name)
    $expected = 'sha256:' + (Get-FileHash -LiteralPath $file.FullName -Algorithm SHA256).Hash.ToLowerInvariant()
    if (@($asset).Count -ne 1 -or $asset.state -ne 'uploaded' -or $asset.size -ne $file.Length -or $asset.digest -ne $expected) {
        throw "GitHub asset verification failed for $name. Review the draft."
    }
}
if ($release.isDraft) {
    & $GitHubCli release edit $tag --repo $repository --draft=false --prerelease --latest=false
    if ($LASTEXITCODE) { throw 'Verified assets remain in the release draft.' }
}
& $GitHubCli release view $tag --repo $repository --json url,isDraft,isPrerelease,assets
if ($LASTEXITCODE) { throw 'Could not read the published release.' }
