const { app, BrowserWindow, globalShortcut } = require('electron');
const path = require('path');
const fs = require('fs');
const express = require('express');
const cors = require('cors');

let mainWindow;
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
    });

    mainWindow.on('closed', () => {
        mainWindow = null;
    });
}

app.whenReady().then(createWindow);

app.on('window-all-closed', () => {
    if (process.platform !== 'darwin') app.quit();
});
