$ErrorActionPreference = 'Stop'

# The plugin docs and managed-settings examples point at this folder.
$installDir = Join-Path $env:ProgramFiles 'Dram'

# Clear the previous version, so files a newer bundle dropped do not stay in the plugin.
if (Test-Path $installDir) {
  Remove-Item $installDir -Recurse -Force
}

$packageParams = @{
  PackageName   = 'dram'
  UnzipLocation = $installDir
  Url64         = '{PLACEHOLDER_URL}'
  Checksum64    = '{PLACEHOLDER_SHA}'
  ChecksumType  = 'sha256'
}

Install-ChocolateyZipPackage @packageParams

Install-BinFile -Name 'dram' -Path (Join-Path $installDir 'plugin\bin\dram.exe')
