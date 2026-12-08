const { app, BrowserWindow, globalShortcut, ipcMain } = require('electron');
const path = require('path');
const fs = require('fs');
const express = require('express');
const cors = require('cors');

let mainWindow;
const gameWindows = new Set();
const GAME_PORT = 3000;

// Dynamic Path Resolution for Portable USB
const exeDir = path.dirname(app.getPath('exe'));
let usbRoot = exeDir;
if (process.platform === 'darwin') {
    usbRoot = path.join(exeDir, '../../../../');
} else {
    usbRoot = path.dirname(exeDir);
}

const dataDir = path.join(usbRoot, 'data');

// Start Local Game Server
const gameApp = express();
gameApp.use(cors());
gameApp.use('/games', express.static(path.join(dataDir, 'games')));

gameApp.listen(GAME_PORT, () => {
    console.log(`Game server running at http://localhost:${GAME_PORT}`);
});

function createWindow() {
    mainWindow = new BrowserWindow({
        width: 1200,
        height: 800,
        webPreferences: {
            nodeIntegration: false,
            contextIsolation: true,
            preload: path.join(dataDir, 'preload.js')
        },
        icon: path.join(dataDir, 'assets', 'icon.png')
    });

    mainWindow.loadFile(path.join(dataDir, 'index.html'));

    globalShortcut.register('Escape', () => {
        mainWindow.webContents.send('panic-trigger');
        // Panic also hides/closes any detached game windows
        for (const win of gameWindows) {
            if (!win.isDestroyed()) win.close();
        }
        gameWindows.clear();
    });

    mainWindow.on('closed', () => {
        mainWindow = null;
    });
}

// Desktop-only: run the game in its own top-level window (separate tab/instance).
// Being a top-level document (not an iframe) lets orientation.lock(),
// fullscreen and viewport sizing work normally -> no "rotate device /
// not in landscape mode" error.
function openGameWindow(url) {
    const gameWin = new BrowserWindow({
        width: 1280,
        height: 720,
        autoHideMenuBar: true,
        fullscreenable: true,
        webPreferences: {
            nodeIntegration: false,
            contextIsolation: true,
            preload: path.join(dataDir, 'preload.js')
        }
    });

    gameWindows.add(gameWin);
    gameWin.on('closed', () => gameWindows.delete(gameWin));

    gameWin.loadURL(url);
    return true;
}

ipcMain.handle('open-game-window', (_event, url) => {
    if (typeof url === 'string' && (url.startsWith('http://localhost:' + GAME_PORT) || url.startsWith('http://127.0.0.1:' + GAME_PORT))) {
        return openGameWindow(url);
    }
    return false;
});

ipcMain.handle('close-game-windows', () => {
    for (const win of gameWindows) {
        if (!win.isDestroyed()) win.close();
    }
    gameWindows.clear();
    return true;
});

app.whenReady().then(createWindow);

app.on('window-all-closed', () => {
    if (process.platform !== 'darwin') app.quit();
});
