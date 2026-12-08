const { app, BrowserWindow, shell } = require('electron');
const path = require('node:path');
const { spawn } = require('node:child_process');

let zebraBridge = null;

function startZebraBridge() {
  if (!app.isPackaged || process.platform !== 'win32') return;
  const bridgePath = path.join(process.resourcesPath, 'KertoZebraControl.exe');
  try {
    zebraBridge = spawn(bridgePath, [], { windowsHide: false, stdio: 'ignore' });
    zebraBridge.on('error', (error) => {
      console.error('KERTO Zebra Control could not start:', error.message);
    });
    zebraBridge.on('exit', (code) => {
      zebraBridge = null;
      console.log('KERTO Zebra Control exited:', code);
    });
  } catch (error) {
    console.error('KERTO Zebra Control launch failed:', error);
  }
}

function createWindow() {
  const win = new BrowserWindow({
    width: 1440,
    height: 960,
    minWidth: 980,
    minHeight: 680,
    backgroundColor: '#080808',
    autoHideMenuBar: false,
    webPreferences: {
      preload: path.join(__dirname, 'preload.cjs'),
      contextIsolation: true,
      nodeIntegration: false,
      sandbox: true
    }
  });
  win.loadFile(path.join(__dirname, '..', 'index.html'));
  win.webContents.setWindowOpenHandler(({ url }) => {
    if (url.startsWith('https://')) shell.openExternal(url);
    return { action: 'deny' };
  });
  win.webContents.on('will-navigate', (event, url) => {
    if (url.startsWith('http://') || url.startsWith('https://')) {
      event.preventDefault();
      shell.openExternal(url);
    }
  });
}

app.whenReady().then(() => {
  startZebraBridge();
  createWindow();
  app.on('activate', () => {
    if (BrowserWindow.getAllWindows().length === 0) createWindow();
  });
});
app.on('before-quit', () => {
  if (zebraBridge && !zebraBridge.killed) {
    try { zebraBridge.kill(); } catch (_) {}
  }
});
app.on('window-all-closed', () => {
  if (process.platform !== 'darwin') app.quit();
});
