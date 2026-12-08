const { contextBridge, ipcRenderer } = require('electron');

contextBridge.exposeInMainWorld('electronAPI', {
    onPanic: (callback) => ipcRenderer.on('panic-trigger', callback),
    getGamePort: () => 3000
});
