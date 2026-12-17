$ErrorActionPreference = 'Stop'
if ($PWD.Path -match '\s') { throw 'Firefox requires a checkout path without spaces.' }
if ((Get-PSDrive $PWD.Drive.Name).Free -lt 50GB) { throw 'Use a fresh larger Windows runner with at least 50 GiB free after checkout.' }
if (!(Test-Path C:\mozilla-build\start-shell.bat)) {
    $file = Join-Path $env:RUNNER_TEMP 'MozillaBuild.exe'
    Invoke-WebRequest https://ftp.mozilla.org/pub/mozilla/libraries/win32/MozillaBuildSetup-4.2.1.exe -OutFile $file
    if ((Get-FileHash $file).Hash -ne '8EF5B3D2087E4867DC75BF19F5E62F12E917F518239415723CC70896B6F1E3D8') { throw 'MozillaBuild checksum mismatch' }
    $sig = Get-AuthenticodeSignature $file
    if ($sig.Status -ne 'Valid' -or $sig.SignerCertificate.Subject -notmatch 'CN=Mozilla Corporation,') { throw 'Unexpected MozillaBuild signature' }
    $process = Start-Process $file -ArgumentList '/S' -Wait -PassThru -WindowStyle Hidden
    if ($process.ExitCode) { throw 'MozillaBuild failed' }
}
$env:USE_MINTTY='0'
$env:MOZCONFIG='liberty/mozconfig.release'
$env:MOZBUILD_STATE_PATH=Join-Path $env:RUNNER_TEMP 'mozbuild'
New-Item -Type Directory $env:MOZBUILD_STATE_PATH -Force | Out-Null
& C:\mozilla-build\start-shell.bat -here -c 'set -e; ./mach --no-interactive bootstrap --application-choice browser --no-system-changes; ./mach build; ./mach package; touch obj-liberty-release/.complete'
if ($LASTEXITCODE -or !(Test-Path 'obj-liberty-release/.complete')) { throw 'Native build failed' }
$src = 'obj-liberty-release/dist/firefox'
if (!(Test-Path "$src/browser/omni.ja")) { throw 'Missing packaged browser' }
New-Item -Type Directory release | Out-Null
Copy-Item $src release/app -Recurse
Set-Content release/app/liberty.ini '[LibertyFox]' -Encoding ascii
Copy-Item liberty/README.md,liberty/Update.ps1,liberty/PRIVACY.md,liberty/SIGNING.md release
Copy-Item liberty/PRIVACY.md release/app
$exe = Get-Item release/app/firefox.exe
if ($exe.VersionInfo.ProductName -ne 'Liberty Fox' -or !$exe.VersionInfo.ProductVersion) { throw 'Check browser/app/module.ver' }
if ((Get-AuthenticodeSignature $exe.FullName).Status -ne 'NotSigned') { throw 'Expected a newly built executable' }
$profile = Join-Path $env:RUNNER_TEMP 'smoke'
New-Item -Type Directory $profile | Out-Null
$shot = Join-Path $env:RUNNER_TEMP 'smoke.png'
$p = Start-Process $exe.FullName -WindowStyle Hidden -ArgumentList "-headless -no-remote -profile ""$profile"" -screenshot ""$shot"" about:blank" -PassThru
if (!$p.WaitForExit(120000) -or $p.ExitCode -or !(Test-Path $shot)) { throw 'Browser smoke test failed' }
