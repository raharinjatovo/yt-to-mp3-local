# yt-to-mp3-local

Télécharge l'audio d'une vidéo YouTube en MP3 sur ton PC Windows, de deux façons :

- **la commande `audio`**, dans cmd, PowerShell et Git Bash ;
- **une extension Chrome** qui propose le téléchargement à chaque vidéo YouTube ou Short.

Le téléchargement et la conversion se font sur ton PC avec [yt-dlp](https://github.com/yt-dlp/yt-dlp) et [ffmpeg](https://ffmpeg.org/), sans site de conversion. Les MP3 arrivent dans ton dossier `Musique` (`%USERPROFILE%\Music`), en qualité maximale, avec le titre et la miniature.

## Installation

Il faut Windows 10 ou 11 et Google Chrome.

### 1. Installer yt-dlp, ffmpeg et Node.js

```powershell
winget install --id yt-dlp.yt-dlp -e
```

```powershell
winget install --id Gyan.FFmpeg -e
```

```powershell
winget install --id OpenJS.NodeJS.LTS -e
```

Node.js ne sert qu'à l'extension Chrome. Ouvre ensuite un **nouveau** terminal et vérifie :

```powershell
yt-dlp --version
ffmpeg -version
node --version
```

### 2. Installer la commande `audio` et le relais Chrome

Télécharge le projet (**Code > Download ZIP**, puis extrais-le, ou `git clone`). Dans le dossier du projet :

```powershell
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

Le script, sans droits administrateur :

- installe avec winget les outils de l'étape 1 qui manquent ;
- copie la commande `audio`, l'extension et le relais dans `%USERPROFILE%\bin` ;
- ajoute ce dossier au `PATH` de l'utilisateur ;
- déclare le relais auprès de Chrome, dans le registre de l'utilisateur (`HKCU`).

### 3. Charger l'extension dans Chrome

1. Ouvre `chrome://extensions`.
2. Active le **Mode développeur**.
3. Clique sur **Charger l'extension non empaquetée**.
4. Choisis `%USERPROFILE%\bin\audio-chrome\extension`.
5. Recharge les onglets YouTube déjà ouverts.

Garde le dossier `%USERPROFILE%\bin\audio-chrome` : Chrome s'en sert à chaque téléchargement.

## Utilisation

Dans un nouveau terminal :

```powershell
audio "https://www.youtube.com/watch?v=aqz-KE-bpKQ"
```

- Mets toujours l'URL entre guillemets. Si elle contient un `&`, le plus simple est de taper `audio` seul, puis de coller l'URL.
- Dans PowerShell, une URL avec `&` se télécharge, mais un message « n'est pas reconnu » peut s'afficher à la fin.
- Pour un autre dossier : `audio "URL" -P "D:\Musique"`. Les autres options de yt-dlp fonctionnent aussi.
- Si la vidéo fait partie d'une playlist, seule la vidéo est téléchargée.

Dans Chrome, réponds à la carte qui s'affiche en bas à droite de YouTube.

## Créer seulement l'alias `audio`, à la main

Sans l'extension, yt-dlp et ffmpeg suffisent :

1. Crée le dossier `%USERPROFILE%\bin`.
2. Copies-y [`bin/audio.cmd`](bin/audio.cmd) (cmd et PowerShell) et [`bin/audio`](bin/audio) (Git Bash).
3. Cherche « variables d'environnement » dans le menu Démarrer, ouvre **Modifier les variables d'environnement pour votre compte**, et ajoute `%USERPROFILE%\bin` à `Path`.
4. Ouvre un nouveau terminal.

## Fonctionnement

```
page YouTube -> extension -> host.js (native messaging) -> audio.cmd -> yt-dlp + ffmpeg -> MP3
```

L'extension n'envoie que l'identifiant de la vidéo. Le relais refuse tout ce qui n'est pas un identifiant YouTube de 11 caractères, et Chrome ne laisse que cette extension l'appeler.

## Dépannage

- **YouTube refuse les téléchargements :** mets yt-dlp à jour avec `winget upgrade yt-dlp.yt-dlp`.
- **`audio` n'est pas reconnu :** ouvre un nouveau terminal.
- **« Specified native messaging host not found » :** relance `install.ps1`, puis redémarre Chrome.

## Désinstallation

```powershell
powershell -ExecutionPolicy Bypass -File .\uninstall.ps1
```

Retire ensuite l'extension dans `chrome://extensions`. yt-dlp, ffmpeg, Node.js et tes MP3 sont conservés.

## Usage responsable

Ne télécharge que des contenus dont tu as les droits ou l'autorisation, et respecte les conditions d'utilisation de YouTube. Projet indépendant, non affilié à YouTube ni à Google.
