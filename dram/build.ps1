# Builds, tests and pushes the dram choco package for $env:DRAM_VERSION (e.g. v0.2.0).
# The URL and checksum come from that version's downloads.json snapshot, which no later release changes.
$ErrorActionPreference = 'Stop'

$version = $env:DRAM_VERSION
if ($version -notmatch '^v[0-9]+\.[0-9]+\.[0-9]+$') {
  Write-Host "DRAM_VERSION '$version' must look like v1.2.3"
  exit 1
}
$bareVersion = $version.Substring(1)

Write-Host "$(get-date) - reading the dram $version download inventory"
$inventory = Invoke-RestMethod "https://releases.infracost.io/dram/$version/downloads.json"
$download = $inventory.downloads | Where-Object { $_.os -eq 'windows' -and $_.arch -eq 'amd64' }
if (-not $download -or -not $download.url -or -not $download.sha256) {
  Write-Host "no windows/amd64 download in the dram $version inventory"
  exit 1
}

if (Test-Path -Path ".\tools") {
  Remove-Item .\tools -Recurse
}
New-Item .\tools -ItemType "directory"

$templatePath = Join-Path $PSScriptRoot "templates"

Get-Content "$templatePath\chocolateyinstall.ps1" | %{$_ -replace "{PLACEHOLDER_URL}", $download.url} | %{$_ -replace "{PLACEHOLDER_SHA}", $download.sha256} | Out-File .\tools\chocolateyinstall.ps1
Copy-Item "$templatePath\chocolateyuninstall.ps1" .\tools\chocolateyuninstall.ps1
Get-Content "$templatePath\dram.nuspec" | %{$_ -replace "{PLACEHOLDER_VERSION}", $bareVersion} | Out-File .\dram.nuspec

Write-Host "$(get-date) - Building choco pkg"
choco pack .\dram.nuspec --version $bareVersion
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

Write-Host "$(get-date) - Testing choco pkg is valid"
choco install dram -dv -y -s .
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

$out = (dram --version)
if ("dram version $version" -ne $out) {
  Write-Host "dram output: $($out) from choco test install did not match expected: 'dram version $version'"
  exit 1
}
Write-Host "$(get-date) - Test install of dram passed --version check: $($out)"

Get-ChildItem *.nupkg
Write-Host "$(get-date) - Pushing to Chocolatey"
choco push "dram.$bareVersion.nupkg" -s https://push.chocolatey.org/ --api-key=$env:CHOCO_API_KEY
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
