$ErrorActionPreference = 'Stop'

# The plugin docs and managed-settings examples point at this folder.
# It also holds the admin's managed-settings.json, so only the files listed in $manifest belong to the package.
$installDir = Join-Path $env:ProgramFiles 'Dram'
$manifest = Join-Path $installDir '.choco-package-files'
$stage = "$installDir.new"
$backup = "$installDir.old"

foreach ($dir in $stage, $backup) {
  if (Test-Path $dir) { Remove-Item $dir -Recurse -Force }
}

# Download and verify into $stage, so a failure leaves the installed version alone.
$packageParams = @{
  PackageName   = 'dram'
  UnzipLocation = $stage
  Url64         = '{PLACEHOLDER_URL}'
  Checksum64    = '{PLACEHOLDER_SHA}'
  ChecksumType  = 'sha256'
}

Install-ChocolateyZipPackage @packageParams

$newFiles = @(Get-ChildItem $stage -Force | ForEach-Object Name)
$oldFiles = @()
if (Test-Path $manifest) { $oldFiles = @(Get-Content $manifest) }

New-Item $installDir, $backup -ItemType Directory -Force | Out-Null
$movedIn = @()
try {
  foreach ($name in @($oldFiles + $newFiles | Sort-Object -Unique)) {
    $path = Join-Path $installDir $name
    if (Test-Path -LiteralPath $path) { Move-Item -LiteralPath $path (Join-Path $backup $name) }
  }
  foreach ($name in $newFiles) {
    Move-Item -LiteralPath (Join-Path $stage $name) (Join-Path $installDir $name)
    $movedIn += $name
  }
} catch {
  foreach ($name in $movedIn) { Remove-Item -LiteralPath (Join-Path $installDir $name) -Recurse -Force }
  Get-ChildItem $backup -Force | Move-Item -Destination $installDir
  throw
}

Set-Content $manifest $newFiles
Remove-Item $stage, $backup -Recurse -Force -ErrorAction SilentlyContinue

Install-BinFile -Name 'dram' -Path (Join-Path $installDir 'plugin\bin\dram.exe')
