const { contextBridge, ipcRenderer } = require('electron');

contextBridge.exposeInMainWorld('electronAPI', {
    onPanic: (callback) => ipcRenderer.on('panic-trigger', callback),
    getGamePort: () => 3000,
    // Desktop-only: launch the game in its own top-level Electron window/tab
    // instead of an iframe (iframe orientation/fullscreen checks fail there).
    openGameWindow: (url) => ipcRenderer.invoke('open-game-window', url),
    closeGameWindows: () => ipcRenderer.invoke('close-game-windows'),
    isDesktop: () => true
});
