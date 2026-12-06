/*
 * Render review images of the isolated shell prototype with Electron.
 * Run with: electron prototype/capture-screenshots.js
 */

const { app, BrowserWindow } = require('electron');
const fs = require('node:fs/promises');
const path = require('node:path');

const prototypeDir = __dirname;
const outputDir = path.join(prototypeDir, 'screenshots');

const pause = milliseconds => new Promise(resolve => setTimeout(resolve, milliseconds));

async function render(window, name, setup = '') {
  await window.loadFile(path.join(prototypeDir, 'index.html'));
  await window.webContents.executeJavaScript('document.fonts.ready');
  if (setup) await window.webContents.executeJavaScript(setup);
  await pause(500);
  const image = await window.webContents.capturePage();
  await fs.writeFile(path.join(outputDir, name), image.toPNG());
  process.stdout.write(`Captured prototype/screenshots/${name}\n`);
}

app.whenReady().then(async () => {
  await fs.mkdir(outputDir, { recursive: true });
  const window = new BrowserWindow({
    width: 1440,
    height: 900,
    useContentSize: true,
    frame: false,
    show: false,
    backgroundColor: '#10131b',
    webPreferences: { offscreen: true }
  });

  await render(window, '01-desktop-day.png', 'revealDock()');
  await render(window, '02-workspace-overview.png', 'openOverview(true)');
  await render(window, '03-settings.png', "launchDemo('settings')");
  await render(window, '04-night-controls.png', "applyThemeMode('night'); togglePanel(quickPanel); revealDock()");
  await render(window, '05-super-shortcuts.png', 'openShortcuts(true)');

  window.destroy();
  app.quit();
}).catch(error => {
  console.error(error);
  app.exit(1);
});
