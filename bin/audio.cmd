@echo off
rem audio URL : telecharge l'audio YouTube en MP3 dans Musique
setlocal DisableDelayedExpansion
set "DEST=%USERPROFILE%\Music"
if "%~1"=="" goto ask
yt-dlp -x --audio-format mp3 --audio-quality 0 --embed-metadata --embed-thumbnail --no-playlist -P "%DEST%" -o "%%(title)s.%%(ext)s" %*
exit /b %ERRORLEVEL%

:ask
set "URL="
set /p "URL=Colle l'URL YouTube : "
if not defined URL exit /b 1
setlocal EnableDelayedExpansion
set "URL=!URL:"=!"
yt-dlp -x --audio-format mp3 --audio-quality 0 --embed-metadata --embed-thumbnail --no-playlist -P "!DEST!" -o "%%(title)s.%%(ext)s" "!URL!"
exit /b %ERRORLEVEL%
