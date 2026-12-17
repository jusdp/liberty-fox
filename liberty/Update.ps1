param([Parameter(Mandatory=$true)][string]$Destination, [Parameter(Mandatory=$true)][ValidatePattern('^[a-fA-F0-9]{40}$')][string]$PublisherThumbprint)
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path -LiteralPath $Destination).Path
if ($root -eq $PSScriptRoot -or !(Test-Path -LiteralPath "$root\mode.txt")) { throw 'Select an existing installation, separate from the new package.' }
if (!(Test-Path -LiteralPath "$PSScriptRoot\app\firefox.exe")) { throw 'Incomplete package.' }
if (Get-Process firefox -ErrorAction SilentlyContinue | Where-Object { $_.Path -eq "$root\app\firefox.exe" }) { throw 'Close Liberty Fox first.' }
$new = Get-AuthenticodeSignature -LiteralPath "$PSScriptRoot\app\firefox.exe"
if ($new.SignerCertificate.Thumbprint -ne $PublisherThumbprint -or $new.Status -ne 'Valid' -or !$new.TimeStamperCertificate) { throw 'A signed and timestamped release is required.' }
if (!(Test-Path -LiteralPath "$PSScriptRoot\app\liberty.ini")) { throw 'Missing native mode support.' }
$backup = Join-Path $root ('previous-' + [guid]::NewGuid().ToString('N'))
$stage = Join-Path $root ('incoming-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $stage,$backup | Out-Null
$parts = @('app','Update.ps1','README.md')
$oldParts = @('app','LibertyFox.exe','Update.ps1','README.md') | Where-Object { Test-Path -LiteralPath "$root\$_" }
foreach ($name in $parts) { Copy-Item -LiteralPath "$PSScriptRoot\$name" -Destination $stage -Recurse }
if (Test-Path -LiteralPath "$root\app\distribution\policies.json") {
    New-Item -ItemType Directory -Path "$stage\app\distribution" -Force | Out-Null
    Copy-Item -LiteralPath "$root\app\distribution\policies.json" -Destination "$stage\app\distribution" -Force
}
try {
    foreach ($name in $oldParts) { Move-Item -LiteralPath "$root\$name" -Destination $backup }
    foreach ($name in $parts) { Move-Item -LiteralPath "$stage\$name" -Destination $root }
} catch {
    foreach ($name in $oldParts) {
        if (Test-Path -LiteralPath "$backup\$name") {
            if (Test-Path -LiteralPath "$root\$name") { Move-Item -LiteralPath "$root\$name" -Destination $stage }
            Move-Item -LiteralPath "$backup\$name" -Destination $root
        }
    }
    throw
}
if ((Get-Content -LiteralPath "$root\mode.txt" -Raw).Trim() -eq 'standard') {
    $shell = New-Object -ComObject WScript.Shell
    $link = $shell.CreateShortcut((Join-Path ([Environment]::GetFolderPath('Programs')) 'Liberty Fox.lnk'))
    $link.TargetPath = "$root\app\firefox.exe"
    $link.WorkingDirectory = "$root\app"
    $link.Save()
}
Write-Output "Updated. Previous files retained in $backup"
