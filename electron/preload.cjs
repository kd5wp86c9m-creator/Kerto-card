const { contextBridge, ipcRenderer } = require('electron');

contextBridge.exposeInMainWorld('kertoDesktop', {
  available: true,
  platform: process.platform,
  getPrinters: () => ipcRenderer.invoke('kerto:printers'),
  printCards: (payload) => ipcRenderer.invoke('kerto:print-cards', payload)
});

window.addEventListener('DOMContentLoaded', () => {
  document.documentElement.dataset.kertoDesktop = 'true';
});
