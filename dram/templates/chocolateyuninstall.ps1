$ErrorActionPreference = 'Stop'

Uninstall-BinFile -Name 'dram'

$installDir = Join-Path $env:ProgramFiles 'Dram'
if (Test-Path $installDir) {
  Remove-Item $installDir -Recurse -Force
}
