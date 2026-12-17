const { spawn } = require('child_process');
const WebSocket = require('ws');
const sleep = ms => new Promise(r => setTimeout(r, ms));
(async () => {
  const srv = spawn('python3', ['-m', 'http.server', '8899'], { cwd: __dirname, stdio: 'ignore' });
  const chrome = spawn('/Applications/Google Chrome.app/Contents/MacOS/Google Chrome',
    ['--headless=new', '--remote-debugging-port=9433', '--use-fake-device-for-media-stream',
     '--use-fake-ui-for-media-stream', '--no-first-run', '--user-data-dir=/tmp/pm-chrome-profile', 'about:blank'],
    { stdio: 'ignore' });
  await sleep(3000);
  try {
    const list = await (await fetch('http://127.0.0.1:9433/json')).json();
    const page = list.find(t => t.type === 'page');
    if (!page) throw new Error('no page target');
    const ws = new WebSocket(page.webSocketDebuggerUrl);
    let id = 0; const pending = {};
    const send = (method, params) => new Promise(res => { const i = ++id; pending[i] = res; ws.send(JSON.stringify({ id: i, method, params })); });
    ws.on('message', d => {
      const m = JSON.parse(d);
      if (m.id && pending[m.id]) { pending[m.id](m.result || m.error); delete pending[m.id]; }
      else if (m.method === 'Runtime.exceptionThrown') console.log('EXCEPTION', JSON.stringify(m.params).slice(0, 300));
    });
    await new Promise(r => ws.on('open', r));
    await send('Page.enable'); await send('Runtime.enable');
    await send('Page.navigate', { url: 'http://127.0.0.1:8899/index.html' });
    await sleep(1500);
    const ev = async expr => (await send('Runtime.evaluate', { expression: expr, returnByValue: true })).result.value;
    console.log('title:', await ev('document.title'));
    const box = JSON.parse(await ev(`(() => { const r = document.getElementById('noteBtn').getBoundingClientRect(); return JSON.stringify({ x: r.x + r.width / 2, y: r.y + r.height / 2 }); })()`));
    await send('Input.dispatchMouseEvent', { type: 'mousePressed', x: box.x, y: box.y, button: 'left', clickCount: 1 });
    await send('Input.dispatchMouseEvent', { type: 'mouseReleased', x: box.x, y: box.y, button: 'left', clickCount: 1 });
    await sleep(900);
    console.log('target:', await ev('target'));
    console.log('sameDisabled:', await ev('document.getElementById("sameBtn").disabled'));
    console.log('nextDisabled:', await ev('document.getElementById("nextBtn").disabled'));
    console.log('canvasW:', await ev('cv.width'), 'canvasH:', await ev('cv.height'));
    console.log('fb:', await ev('document.getElementById("fb").textContent'));
    console.log('micState:', await ev('micStream ? micStream.active : "no-stream"'));
    console.log('acState:', await ev('ac ? ac.state : "no-ctx"'));
    ws.close();
  } finally {
    srv.kill(); chrome.kill();
  }
  process.exit(0);
})().catch(e => { console.error('SMOKE FAIL', e.message); process.exit(1); });