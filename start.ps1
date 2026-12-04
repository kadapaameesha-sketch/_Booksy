param(
    [int]$Port = 8080
)
$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
& (Join-Path $root "build.ps1")
& (Join-Path $root "BooksyServer.exe") --port $Port --public (Join-Path $root "public") --db (Join-Path $root "booksy.db")
