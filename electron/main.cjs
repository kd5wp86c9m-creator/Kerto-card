const { app, BrowserWindow, shell, ipcMain } = require('electron');
const path = require('node:path');
const fs = require('node:fs');
const { spawn } = require('node:child_process');

let mainWindow = null;

function createWindow() {
  mainWindow = new BrowserWindow({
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
  mainWindow.loadFile(path.join(__dirname, '..', 'index.html'));
  mainWindow.webContents.setWindowOpenHandler(({ url }) => {
    if (url.startsWith('https://')) shell.openExternal(url);
    return { action: 'deny' };
  });
  mainWindow.webContents.on('will-navigate', (event, url) => {
    if (url.startsWith('http://') || url.startsWith('https://')) {
      event.preventDefault();
      shell.openExternal(url);
    }
  });
  mainWindow.on('closed', () => { mainWindow = null; });
}


function zebraDriverStatus() {
  const base = app.isPackaged ? process.resourcesPath : path.resolve(__dirname, '..', 'drivers');
  const win = path.join(base, 'windows', 'DZCG.01.11.00.00.exe');
  const mac = path.join(base, 'macos', 'Signed_Zebra_ZC_Card_Printer_Mac_Driver-DZCG.1.0.10.0.pkg');
  return { platform: process.platform, windowsInstallerAvailable: fs.existsSync(win), macInstallerAvailable: fs.existsSync(mac), windowsInstallerPath: fs.existsSync(win) ? win : null, macInstallerPath: fs.existsSync(mac) ? mac : null };
}

ipcMain.handle('kerto:zebra-driver-status', async () => zebraDriverStatus());

ipcMain.handle('kerto:install-zebra-driver', async () => {
  const status = zebraDriverStatus();
  if (process.platform === 'win32') {
    if (!status.windowsInstallerAvailable) {
      const url = 'https://www.zebra.com/us/en/support-downloads/printers/card/zc300.html';
      await shell.openExternal(url);
      return { success: false, bundled: false, message: 'Inštalátor nie je pribalený. Otvorila sa oficiálna podpora Zebra.' };
    }
    const file = status.windowsInstallerPath.replace(/'/g, "''");
    return await new Promise((resolve, reject) => {
      const child = spawn('powershell.exe', ['-NoProfile', '-ExecutionPolicy', 'Bypass', '-Command', "Start-Process -FilePath '" + file + "' -Verb RunAs -Wait"], { windowsHide: true });
      child.once('error', reject);
      child.once('exit', code => code === 0 ? resolve({ success: true, bundled: true, message: 'Inštalátor Zebra sa ukončil. Obnov zoznam tlačiarní.' }) : reject(new Error('Inštalátor Zebra skončil s kódom ' + code + '.')));
    });
  }
  if (process.platform === 'darwin') {
    if (!status.macInstallerAvailable) {
      await shell.openExternal('https://www.zebra.com/us/en/support-downloads/printers/card/zc300.html');
      return { success: false, bundled: false, message: 'Mac PKG nie je pribalený. Otvorila sa oficiálna podpora Zebra.' };
    }
    const error = await shell.openPath(status.macInstallerPath);
    if (error) throw new Error(error);
    return { success: true, bundled: true, message: 'Otvoril sa inštalátor Zebra pre macOS.' };
  }
  throw new Error('Inštalácia ovládača je podporovaná iba v desktopovej verzii Windows a macOS.');
});

ipcMain.handle('kerto:open-zebra-driver', async () => {
  const url = 'https://www.zebra.com/us/en/support-downloads/printers/card/zc300.html';
  await shell.openExternal(url);
  return { success: true, url };
});

ipcMain.handle('kerto:printers', async () => {
  if (!mainWindow || mainWindow.isDestroyed()) throw new Error('Okno aplikácie nie je dostupné.');
  const printers = await mainWindow.webContents.getPrintersAsync();
  return {
    platform: process.platform,
    printers: printers.map(p => ({ name: p.name, displayName: p.displayName || p.name, isDefault: !!p.isDefault, status: p.status }))
  };
});

ipcMain.handle('kerto:print-cards', async (_event, payload) => {
  if (!payload || typeof payload.printerName !== 'string' || !payload.printerName.trim()) throw new Error('Nie je vybraná tlačiareň.');
  if (!Array.isArray(payload.pages) || payload.pages.length < 1 || payload.pages.length > 2) throw new Error('Tlačový podklad musí obsahovať jednu alebo dve strany.');
  for (const page of payload.pages) {
    if (typeof page !== 'string' || !/^[A-Za-z0-9+/=]+$/.test(page)) throw new Error('Neplatné PNG dáta.');
  }
  const width = Math.max(353, Math.min(500000, Number(payload.cardWidthMicrons) || 85600));
  const height = Math.max(353, Math.min(500000, Number(payload.cardHeightMicrons) || 53980));
  const pageMarkup = payload.pages.map((png, i) => `<section class="page"><img src="data:image/png;base64,${png}" /></section>`).join('');
  const printHtml = `<!doctype html><html><head><meta charset="utf-8"><style>
    @page{size:${width/1000}mm ${height/1000}mm;margin:0}
    *{box-sizing:border-box}html,body{margin:0;padding:0;width:${width/1000}mm;background:#fff}
    .page{width:${width/1000}mm;height:${height/1000}mm;overflow:hidden;page-break-after:always;break-after:page}
    .page:last-child{page-break-after:auto;break-after:auto}
    img{display:block;width:100%;height:100%;object-fit:fill}
  </style></head><body>${pageMarkup}</body></html>`;
  const printWindow = new BrowserWindow({
    show: false,
    width: 900,
    height: 600,
    webPreferences: { sandbox: true, contextIsolation: true, nodeIntegration: false }
  });
  try {
    await printWindow.loadURL('data:text/html;charset=utf-8,' + encodeURIComponent(printHtml));
    return await new Promise((resolve, reject) => {
      printWindow.webContents.print({
        silent: true,
        printBackground: true,
        deviceName: payload.printerName,
        margins: { marginType: 'none' },
        pageSize: { width, height },
        ...(payload.duplex && payload.pages.length === 2 ? { duplexMode: 'longEdge' } : {})
      }, (success, failureReason) => {
        if (success) resolve({ success: true, message: 'Tlačová úloha bola odovzdaná ovládaču ' + payload.printerName + '.' });
        else reject(new Error(failureReason || 'Systémový tlačový systém úlohu odmietol.'));
      });
    });
  } finally {
    if (!printWindow.isDestroyed()) printWindow.close();
  }
});

app.whenReady().then(() => {
  createWindow();
  app.on('activate', () => {
    if (BrowserWindow.getAllWindows().length === 0) createWindow();
  });
});
app.on('window-all-closed', () => {
  if (process.platform !== 'darwin') app.quit();
});
