$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$csc = "C:\Windows\Microsoft.NET\Framework64\v4.0.30319\csc.exe"
$outExe = Join-Path $root "BooksyServer.exe"
$sources = Get-ChildItem (Join-Path $root "server\*.cs") | ForEach-Object { $_.FullName }

& $csc /platform:x64 /nologo /optimize+ /r:System.Web.Extensions.dll /out:$outExe $sources
if ($LASTEXITCODE -ne 0) {
    exit $LASTEXITCODE
}
Write-Host "Built $outExe"
