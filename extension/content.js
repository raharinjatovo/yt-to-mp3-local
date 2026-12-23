// Pose la question a chaque nouvelle video YouTube (/watch et /shorts).
(() => {
  const CSS = `
    .stack { position: fixed; right: 24px; bottom: 24px; z-index: 2147483647;
      display: flex; flex-direction: column; gap: 12px; width: 320px; max-width: calc(100vw - 48px); }
    .card { background: #212121; color: #fff; border: 1px solid #4a4a4a; border-radius: 12px;
      padding: 16px; font: 14px/1.4 Roboto, Arial, sans-serif; box-shadow: 0 4px 16px #0008; }
    .text { overflow-wrap: anywhere; }
    .row { display: flex; gap: 8px; margin-top: 12px; }
    button { flex: 1; padding: 9px 12px; border: 0; border-radius: 18px; cursor: pointer;
      font: 500 14px Roboto, Arial, sans-serif; background: #3d3d3d; color: #fff; }
    button.yes { background: #fff; color: #0f0f0f; }
    button:hover { opacity: .88; }
    button:focus-visible { outline: 2px solid #3ea6ff; outline-offset: 2px; }`;

  const host = document.createElement('div');
  host.id = 'audio-mp3-extension';
  const root = host.attachShadow({ mode: 'closed' });
  const style = document.createElement('style');
  style.textContent = CSS;
  const stack = document.createElement('div');
  stack.className = 'stack';
  root.append(style, stack);

  let current = null;
  let question = null;

  function videoIdFromUrl() {
    const id = location.pathname === '/watch'
      ? new URLSearchParams(location.search).get('v')
      : location.pathname.match(/^\/shorts\/([^/]+)/)?.[1];
    return /^[\w-]{11}$/.test(id || '') ? id : null;
  }

  function makeCard(text, buttons) {
    const card = document.createElement('div');
    card.className = 'card';
    card.setAttribute('role', 'status');
    stack.append(card);
    setCard(card, text, buttons);
    return card;
  }

  function setCard(card, text, buttons = []) {
    const p = document.createElement('div');
    p.className = 'text';
    p.textContent = text;
    card.replaceChildren(p);
    if (!buttons.length) return;
    const row = document.createElement('div');
    row.className = 'row';
    for (const [label, action, cls] of buttons) {
      const b = document.createElement('button');
      b.textContent = label;
      if (cls) b.className = cls;
      // isTrusted : seul un vrai clic compte, pas un clic simule par la page.
      b.addEventListener('click', (e) => { if (e.isTrusted) action(); });
      row.append(b);
    }
    card.append(row);
  }

  function ask(videoId) {
    const card = makeCard('Télécharger cette vidéo en MP3 ?', [
      ['Télécharger', () => { question = null; download(card, videoId); }, 'yes'],
      ['Non', () => { question = null; card.remove(); }],
    ]);
    question = card;
  }

  function download(card, videoId) {
    const title = document.title.replace(/^\(\d+\)\s*/, '').replace(/ - YouTube$/, '') || videoId;
    setCard(card, `Téléchargement en cours : ${title}`);
    let answered = false;
    const finish = (msg) => {
      if (answered) return;
      answered = true;
      if (msg.ok) {
        setCard(card, `MP3 enregistré dans Musique : ${title}`);
        setTimeout(() => card.remove(), 6000);
      } else {
        setCard(card, `Échec du téléchargement : ${title}. ${msg.error}`, [
          ['Réessayer', () => download(card, videoId), 'yes'],
          ['Fermer', () => card.remove()],
        ]);
      }
    };
    try {
      const port = chrome.runtime.connect({ name: 'mp3' });
      port.onMessage.addListener((msg) => { finish(msg); port.disconnect(); });
      port.onDisconnect.addListener(() => finish({ ok: false, error: 'L\'extension a été interrompue.' }));
      port.postMessage({ videoId });
    } catch {
      finish({ ok: false, error: 'Recharge la page YouTube, puis réessaie.' });
    }
  }

  // YouTube change de video sans recharger la page : on surveille l'adresse.
  function check() {
    if (!host.isConnected) document.documentElement.append(host);
    const id = videoIdFromUrl();
    if (id === current) return;
    current = id;
    question?.remove();
    question = null;
    if (id) ask(id);
  }
  check();
  setInterval(check, 500);
})();
