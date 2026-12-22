$ErrorActionPreference = 'Stop'

Uninstall-BinFile -Name 'dram'

# Remove only the package's files; the admin's managed-settings.json stays.
$installDir = Join-Path $env:ProgramFiles 'Dram'
$manifest = Join-Path $installDir '.choco-package-files'
if (Test-Path $manifest) {
  foreach ($name in Get-Content $manifest) {
    $path = Join-Path $installDir $name
    if (Test-Path -LiteralPath $path) { Remove-Item -LiteralPath $path -Recurse -Force }
  }
  Remove-Item $manifest
}
if ((Test-Path $installDir) -and -not (Get-ChildItem $installDir -Force)) {
  Remove-Item $installDir
}
