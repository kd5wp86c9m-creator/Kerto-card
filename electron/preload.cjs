const { contextBridge, ipcRenderer } = require('electron');

contextBridge.exposeInMainWorld('kertoDesktop', {
  available: true,
  platform: process.platform,
  getPrinters: () => ipcRenderer.invoke('kerto:printers'),\n  openZebraDriverPage: () => ipcRenderer.invoke('kerto:open-zebra-driver'),
  printCards: (payload) => ipcRenderer.invoke('kerto:print-cards', payload)
});

window.addEventListener('DOMContentLoaded', () => {
  document.documentElement.dataset.kertoDesktop = 'true';
});
