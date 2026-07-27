$ErrorActionPreference = "Stop"

$ProjectRoot = Split-Path -Parent $PSScriptRoot
$SymbolsDir = Join-Path $ProjectRoot "build\symbols"
New-Item -ItemType Directory -Force -Path $SymbolsDir | Out-Null

flutter build appbundle --release --obfuscate --split-debug-info="$SymbolsDir"
