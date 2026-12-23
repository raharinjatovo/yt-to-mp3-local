// Relais entre Chrome (native messaging) et la commande "audio".
const { spawn } = require('node:child_process');
const path = require('node:path');

const AUDIO = path.resolve(__dirname, '..', '..', 'audio.cmd');
let buffer = Buffer.alloc(0);

function send(msg) {
  const body = Buffer.from(JSON.stringify(msg), 'utf8');
  const size = Buffer.alloc(4);
  size.writeUInt32LE(body.length);
  process.stdout.write(Buffer.concat([size, body]));
}
process.stdout.on('error', () => {}); // Chrome ferme : le telechargement continue

function download(videoId) {
  // Seul un identifiant YouTube valide atteint la ligne de commande.
  if (typeof videoId !== 'string' || !/^[\w-]{11}$/.test(videoId)) {
    return send({ ok: false, error: 'Identifiant de vidéo invalide.' });
  }
  const url = `https://www.youtube.com/watch?v=${videoId}`;
  const child = spawn('cmd.exe', ['/d', '/s', '/c', `""${AUDIO}" ${url} -q --encoding utf-8"`], {
    windowsVerbatimArguments: true, // guillemets geres ici : chemins avec espaces ou parentheses
    windowsHide: true,
    stdio: ['ignore', 'ignore', 'pipe'],
  });
  let err = '';
  child.stderr.on('data', (d) => { err = (err + d.toString('utf8')).slice(-4000); });
  child.on('error', (e) => send({ ok: false, error: e.message }));
  child.on('close', (code) => {
    if (code === 0) return send({ ok: true });
    const line = err.split(/\r?\n/).filter((l) => l.startsWith('ERROR:')).pop();
    send({ ok: false, error: (line || err.trim() || `Code d'erreur ${code}`).slice(0, 400) });
  });
}

process.stdin.on('data', (chunk) => {
  buffer = Buffer.concat([buffer, chunk]);
  while (buffer.length >= 4) {
    const size = buffer.readUInt32LE(0);
    if (size > 10000) process.exit(1);
    if (buffer.length < 4 + size) return;
    const body = buffer.subarray(4, 4 + size).toString('utf8');
    buffer = buffer.subarray(4 + size);
    let msg;
    try { msg = JSON.parse(body); } catch { send({ ok: false, error: 'Message illisible.' }); continue; }
    download(msg?.videoId);
  }
});
