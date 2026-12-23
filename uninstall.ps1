# Retire la commande "audio" et le relais Chrome. yt-dlp, ffmpeg, Node et les MP3 sont conservés.
param([string]$InstallDir = (Join-Path $env:USERPROFILE 'bin'))
$ErrorActionPreference = 'Stop'
$InstallDir = $InstallDir.TrimEnd('\')

$regKey = 'HKCU:\Software\Google\Chrome\NativeMessagingHosts\com.audio_mp3.host'
if (Test-Path $regKey) { Remove-Item $regKey -Recurse }

foreach ($file in 'audio.cmd', 'audio') {
    $target = Join-Path $InstallDir $file
    if ((Test-Path -LiteralPath $target) -and ((Get-Content -LiteralPath $target -Raw) -match 'yt-dlp')) {
        Remove-Item -LiteralPath $target
    }
}
$app = Join-Path $InstallDir 'audio-chrome'
if (Test-Path -LiteralPath $app) { Remove-Item -LiteralPath $app -Recurse -Force }

# Le dossier et son entrée PATH ne sont retirés que s'il ne reste rien d'autre dedans
if ((Test-Path -LiteralPath $InstallDir) -and -not (Get-ChildItem -LiteralPath $InstallDir -Force)) {
    Remove-Item -LiteralPath $InstallDir
    $envKey = [Microsoft.Win32.Registry]::CurrentUser.OpenSubKey('Environment', $true)
    $raw = [string]$envKey.GetValue('Path', '', 'DoNotExpandEnvironmentNames')
    $kept = $raw -split ';' | Where-Object { [Environment]::ExpandEnvironmentVariables($_).TrimEnd('\') -ne $InstallDir }
    $envKey.SetValue('Path', ($kept -join ';'), 'ExpandString')
    $envKey.Close()
}
Write-Host 'Désinstallé. Retire aussi l''extension dans chrome://extensions.'
