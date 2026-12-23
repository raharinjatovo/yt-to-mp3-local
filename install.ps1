# Installe la commande "audio" et le relais Chrome pour l'utilisateur courant.
param([string]$InstallDir = (Join-Path $env:USERPROFILE 'bin'))
$ErrorActionPreference = 'Stop'
$HostName = 'com.audio_mp3.host'

function Update-SessionPath {
    $env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' + [Environment]::GetEnvironmentVariable('Path', 'User')
}

# 1. Outils requis : installés avec winget s'ils manquent
Update-SessionPath
$tools = [ordered]@{ 'yt-dlp' = 'yt-dlp.yt-dlp'; 'ffmpeg' = 'Gyan.FFmpeg'; 'node' = 'OpenJS.NodeJS.LTS' }
foreach ($name in $tools.Keys) {
    if (-not (Get-Command $name -CommandType Application -ErrorAction SilentlyContinue)) {
        Write-Host "$name est absent, installation avec winget..."
        winget install --id $tools[$name] -e
        Update-SessionPath
    }
    if (-not (Get-Command $name -CommandType Application -ErrorAction SilentlyContinue)) {
        throw "$name est introuvable. Installe-le (voir README), ouvre un nouveau terminal, puis relance ce script."
    }
    Write-Host "[ok] $name"
}
$node = (Get-Command node -CommandType Application | Select-Object -First 1).Source

# 2. Commande audio
New-Item -ItemType Directory -Force $InstallDir | Out-Null
$InstallDir = (Resolve-Path -LiteralPath $InstallDir).ProviderPath.TrimEnd('\')
foreach ($file in 'audio.cmd', 'audio') {
    $target = Join-Path $InstallDir $file
    if ((Test-Path -LiteralPath $target) -and ((Get-Content -LiteralPath $target -Raw) -notmatch 'yt-dlp')) {
        throw "$target existe déjà et n'appartient pas à ce projet. Rien n'a été remplacé."
    }
}
Copy-Item (Join-Path $PSScriptRoot 'bin\audio.cmd'), (Join-Path $PSScriptRoot 'bin\audio') $InstallDir -Force

# 3. Extension et relais
$app = Join-Path $InstallDir 'audio-chrome'
New-Item -ItemType Directory -Force "$app\extension", "$app\host" | Out-Null
Copy-Item (Join-Path $PSScriptRoot 'extension\*') "$app\extension" -Force
Copy-Item (Join-Path $PSScriptRoot 'host\host.js') "$app\host" -Force
$oem = [Text.Encoding]::GetEncoding([Globalization.CultureInfo]::CurrentCulture.TextInfo.OEMCodePage)
[IO.File]::WriteAllText("$app\host\host.cmd", "@echo off`r`n`"$node`" `"%~dp0host.js`"`r`n", $oem)

# L'identifiant de l'extension découle de la clé publique du manifeste
$key = (Get-Content -LiteralPath "$app\extension\manifest.json" -Raw -Encoding UTF8 | ConvertFrom-Json).key
$hash = [Security.Cryptography.SHA256]::Create().ComputeHash([Convert]::FromBase64String($key))
$id = -join ($hash[0..15] | ForEach-Object { [char](97 + ($_ -shr 4)); [char](97 + ($_ -band 15)) })
$manifest = [ordered]@{
    name = $HostName; description = 'Lance la commande audio'; path = "$app\host\host.cmd"
    type = 'stdio'; allowed_origins = @("chrome-extension://$id/")
}
$manifestPath = "$app\host\$HostName.json"
[IO.File]::WriteAllText($manifestPath, ($manifest | ConvertTo-Json), (New-Object Text.UTF8Encoding $false))
$regKey = "HKCU:\Software\Google\Chrome\NativeMessagingHosts\$HostName"
New-Item -Path $regKey -Force | Out-Null
Set-Item -Path $regKey -Value $manifestPath

# 4. PATH utilisateur
$envKey = [Microsoft.Win32.Registry]::CurrentUser.OpenSubKey('Environment', $true)
$raw = [string]$envKey.GetValue('Path', '', 'DoNotExpandEnvironmentNames')
$known = $raw -split ';' | ForEach-Object { [Environment]::ExpandEnvironmentVariables($_).TrimEnd('\') }
if ($known -notcontains $InstallDir) {
    $envKey.SetValue('Path', ($raw.TrimEnd(';') + ";$InstallDir").TrimStart(';'), 'ExpandString')
    # Prévient Windows, pour que les nouveaux terminaux voient le changement
    [Environment]::SetEnvironmentVariable('YT_MP3_NOTIFY', '1', 'User')
    [Environment]::SetEnvironmentVariable('YT_MP3_NOTIFY', $null, 'User')
}
$envKey.Close()

Write-Host ''
Write-Host 'Installation terminée. Ouvre un nouveau terminal pour utiliser : audio "URL"'
Write-Host 'Pour Chrome : chrome://extensions > Mode développeur > Charger l''extension non empaquetée, puis choisis :'
Write-Host "  $app\extension"
