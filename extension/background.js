// Relie la page YouTube au relais Windows, qui lance la commande "audio".
const HOST = 'com.audio_mp3.host';

chrome.runtime.onConnect.addListener((page) => {
  if (page.name !== 'mp3') return;
  let pageOpen = true;
  let finished = false;
  page.onDisconnect.addListener(() => { pageOpen = false; });
  const reply = (msg) => { if (pageOpen) page.postMessage(msg); };

  page.onMessage.addListener(({ videoId }) => {
    // Le port natif garde le service worker actif pendant le telechargement,
    // meme si l'onglet est ferme entre-temps.
    const native = chrome.runtime.connectNative(HOST);
    native.onMessage.addListener((msg) => {
      finished = true;
      reply(msg);
      native.disconnect();
    });
    native.onDisconnect.addListener(() => {
      const err = chrome.runtime.lastError?.message;
      if (!finished) reply({ ok: false, error: err || 'Le relais Windows s\'est arrêté.' });
    });
    native.postMessage({ videoId });
  });
});
