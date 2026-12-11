[CmdletBinding()]
param(
    [Parameter(Mandatory)] [string] $ExecutablePath,
    [Parameter(Mandatory)] [string] $OutputDirectory,
    [switch] $StageOnly
)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$root = (Resolve-Path "$PSScriptRoot/..").Path
$exe = (Resolve-Path -LiteralPath $ExecutablePath).Path
$cargo = Get-Content -LiteralPath "$root/Cargo.toml" -Raw
if ($cargo -cnotmatch '(?m)^version = "((?:0|[1-9][0-9]*)\.(?:0|[1-9][0-9]*)\.(?:0|[1-9][0-9]*))"\r?$') {
    throw 'Cannot read the release version from Cargo.toml.'
}
$version = $Matches[1]
if (Test-Path -LiteralPath $OutputDirectory) { throw "Choose a new output directory: $OutputDirectory" }
$output = (New-Item -ItemType Directory -Path $OutputDirectory).FullName
$work = Join-Path ([IO.Path]::GetTempPath()) ('veloedit-paf-' + [guid]::NewGuid().ToString('N'))
if ($StageOnly) { $work = $output }
$tree = Join-Path $work 'VeloEditPortable'
$info = Join-Path $tree 'App/AppInfo'
$source = Join-Path $tree 'Other/Source'
New-Item -ItemType Directory -Path $info, "$tree/Data", $source -Force | Out-Null

# This natively portable executable is also the package entry point.
# Windows resolves its adjacent "data" path to the package's "Data" folder.
Copy-Item -LiteralPath $exe -Destination "$tree/VeloEditPortable.exe"
Copy-Item -LiteralPath "$root/LICENSE" -Destination "$source/LICENSE"
@'
VeloEdit Portable uses the natively portable VeloEdit executable.
The VeloEdit source and packaging scripts are available at:
https://github.com/SeanShaffer88/VeloEdit
See LICENSE for the MIT license.
'@ | Set-Content -LiteralPath "$source/Readme.txt" -Encoding ascii
Copy-Item -LiteralPath "$root/assets/veloedit.ico" -Destination "$info/appicon.ico"
Add-Type -AssemblyName System.Drawing
$baseIcon = [Drawing.Icon]::new("$info/appicon.ico")
try {
    foreach ($size in @(16, 32, 128)) {
        $icon = [Drawing.Icon]::new($baseIcon, $size, $size)
        try {
            $bitmap = $icon.ToBitmap()
            try { $bitmap.Save("$info/appicon_$size.png", [Drawing.Imaging.ImageFormat]::Png) }
            finally { $bitmap.Dispose() }
        } finally { $icon.Dispose() }
    }
} finally { $baseIcon.Dispose() }

@"
[Format]
Type=PortableApps.comFormat
Version=3.9
[Details]
Name=VeloEdit Portable
AppID=VeloEditPortable
Publisher=Sean Shaffer
Homepage=github.com/SeanShaffer88/VeloEdit
Category=Development
Description=Open and edit large text and binary files.
Language=English
[License]
Shareable=true
OpenSource=true
Freeware=true
CommercialUse=true
[Version]
PackageVersion=$version.0
DisplayVersion=$version
[Dependencies]
Requires64bitOS=yes
[Control]
Icons=1
Start=VeloEditPortable.exe
"@ | Set-Content -LiteralPath "$info/appinfo.ini" -Encoding ascii
@'
[MainDirectories]
RemoveAppDirectory=true
RemoveDataDirectory=false
RemoveOtherDirectory=true
'@ | Set-Content -LiteralPath "$info/installer.ini" -Encoding ascii
@'
<!doctype html>
<html lang="en"><meta charset="utf-8"><title>VeloEdit Portable</title>
<h1>VeloEdit Portable</h1>
<p>Open VeloEditPortable.exe to start VeloEdit. Your settings and recovery files stay in the Data folder.</p>
<p>To move the app, close it and move the entire VeloEditPortable folder.</p>
<p>To move settings from an old portable ZIP, close both copies. Copy the contents of the old data folder to the new Data folder. Keep a backup first.</p>
<p><a href="Other/Source/LICENSE">MIT license</a></p></html>
'@ | Set-Content -LiteralPath "$tree/help.html" -Encoding ascii

if ($StageOnly) { Write-Output $tree; return }

function Get-PinnedFile([string] $Uri, [string] $Destination, [string] $Sha256) {
    Invoke-WebRequest -Uri $Uri -OutFile $Destination -TimeoutSec 120 -MaximumRedirection 5
    if ((Get-FileHash -LiteralPath $Destination -Algorithm SHA256).Hash -ine $Sha256) {
        throw "SHA-256 mismatch: $Destination"
    }
}

$sevenZip = (Get-Command 7z.exe -ErrorAction SilentlyContinue).Source
if (-not $sevenZip) { $sevenZip = "$env:ProgramFiles/7-Zip/7z.exe" }
if (-not (Test-Path -LiteralPath $sevenZip -PathType Leaf)) { throw '7-Zip is required.' }
$pins = Get-Content -LiteralPath "$root/installer/portableapps-tools.json" -Raw | ConvertFrom-Json
$shared = (New-Item -ItemType Directory -Path "$work/tools").FullName
foreach ($pin in $pins.tools.PSObject.Properties) {
    Get-PinnedFile "https://raw.githubusercontent.com/SeanShaffer88/DevTools/$($pins.commit)/portableapps/tools/$($pin.Name)" "$shared/$($pin.Name)" $pin.Value
}
# Keep the downloaded tool outside the folder scanned for PAF outputs.
$installer = "$shared/installer.paf.exe"
Get-PinnedFile $pins.installer.url $installer $pins.installer.sha256
& $sevenZip x -y "-o$work/builder" $installer | Out-Null
if ($LASTEXITCODE -ne 0) { throw 'Could not extract the pinned PortableApps.com Installer tool.' }

& "$shared/build-paf.ps1" -PackageDir $tree -InstallerDir "$work/builder" -Icon "$info/appicon.ico" -SevenZip $sevenZip -AllowStockBanner -NoLauncher
$pafName = "VeloEditPortable_$version.paf.exe"
$verified = (New-Item -ItemType Directory -Path "$work/verify").FullName
& $sevenZip x -y "-o$verified" "$work/$pafName" | Out-Null
if ($LASTEXITCODE -ne 0) { throw 'Could not inspect the PAF payload.' }
$payload = Join-Path $verified 'VeloEditPortable.exe'
if ((Get-FileHash -LiteralPath $payload).Hash -cne (Get-FileHash -LiteralPath $exe).Hash) {
    throw 'The portable entry point does not match the x64 release binary.'
}
function Invoke-PortableCheck([string[]] $Arguments) {
    $outFile = Join-Path $work 'portable-check.out'
    $errFile = Join-Path $work 'portable-check.err'
    $process = Start-Process -FilePath $payload -ArgumentList $Arguments -WorkingDirectory $work -WindowStyle Hidden -RedirectStandardOutput $outFile -RedirectStandardError $errFile -PassThru
    if (-not $process.WaitForExit(10000)) {
        $process.Kill()
        throw 'The extracted portable program did not exit.'
    }
    if ($process.ExitCode -ne 0 -or (Get-Item -LiteralPath $errFile).Length -ne 0) {
        throw "Portable check failed: $(Get-Content -LiteralPath $errFile -Raw)"
    }
    (Get-Content -LiteralPath $outFile -Raw).Trim()
}

$data = (New-Item -ItemType Directory -Path "$verified/Data" -Force).FullName
$marker = Join-Path $data 'package-test.txt'
'Keep this file' | Set-Content -LiteralPath $marker
if ((Invoke-PortableCheck @('--version')) -cne "VeloEdit $version") {
    throw 'The extracted portable entry point does not report the correct version.'
}
$dryRun = Invoke-PortableCheck @('--clean','--dry-run')
if ($dryRun -notmatch '[\\/]verify[\\/]data \(1 item\(s\) inside\)' -or -not (Test-Path -LiteralPath $marker -PathType Leaf)) {
    throw 'The portable entry point did not find its own Data folder without changing it.'
}
Copy-Item -LiteralPath "$work/$pafName" -Destination "$output/$pafName"

$makensis = (Get-Command makensis.exe -ErrorAction SilentlyContinue).Source
if (-not $makensis) {
    $makensis = Join-Path (Get-Item -LiteralPath 'Env:ProgramFiles(x86)').Value 'NSIS/makensis.exe'
}
if (-not (Test-Path -LiteralPath $makensis -PathType Leaf)) { throw 'NSIS is required.' }
& $makensis "-DEXE_PATH=$exe" "-DOUT_DIR=$output" "$root/installer/VeloEdit.nsi"
$setupName = "VeloEdit-v$version-x64-Setup.exe"
if ($LASTEXITCODE -ne 0 -or -not (Test-Path -LiteralPath "$output/$setupName" -PathType Leaf)) {
    throw 'NSIS did not produce the Setup EXE.'
}

@($setupName, $pafName) | ForEach-Object {
    "$((Get-FileHash -LiteralPath "$output/$_").Hash.ToLowerInvariant())  $_"
} | Set-Content -LiteralPath "$output/SHA256SUMS.txt" -Encoding ascii
Get-ChildItem -LiteralPath $output | Format-Table Name, Length
