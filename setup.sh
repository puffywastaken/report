#!/bin/bash

# MuniPortal Setup Script
echo "🏗️  Initializing MuniPortal Project Structure..."

# Create Root Directories
mkdir -p bin
mkdir -p data/games
mkdir -p data/plugins
mkdir -p data/assets
mkdir -p builds

# Initialize Node Project if package.json doesn't exist
if [ ! -f package.json ]; then
    echo "📦 Initializing npm project..."
    npm init -y
    npm install express cors
    npm install --save-dev @electron-forge/cli @electron-forge/maker-zip @electron-forge/maker-dmg @electron-forge/maker-squirrel @electron-forge/maker-deb
    npx electron-forge import
fi

# Create Basic Boilerplate Files if they don't exist

# main.js
if [ ! -f main.js ]; then
    cat > main.js << 'EOF'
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
EOF
fi

# preload.js
if [ ! -f data/preload.js ]; then
    cat > data/preload.js << 'EOF'
const { contextBridge, ipcRenderer } = require('electron');

contextBridge.exposeInMainWorld('electronAPI', {
    onPanic: (callback) => ipcRenderer.on('panic-trigger', callback),
    getGamePort: () => 3000
});
EOF
fi

# index.html (Basic Placeholder)
if [ ! -f data/index.html ]; then
    cat > data/index.html << 'EOF'
<!DOCTYPE html>
<html>
<head><title>MuniPortal</title></head>
<body>
    <h1>MuniResearchPortal</h1>
    <p>System Ready. Waiting for LO.</p>
    <iframe id="resourceFrame" src="about:blank"></iframe>
</body>
</html>
EOF
fi

# forge.config.js
if [ ! -f forge.config.js ]; then
    cat > forge.config.js << 'EOF'
module.exports = {
  packagerConfig: {
    name: 'MuniPortal',
    icon: './data/assets/icon',
    asar: true,
    out: './builds'
  },
  makers: [
    { name: '@electron-forge/maker-zip', platforms: ['darwin', 'linux', 'win32'] },
    { name: '@electron-forge/maker-dmg', config: { title: 'MuniPortal' } },
    { name: '@electron-forge/maker-squirrel', config: { name: 'MuniPortal' } }
  ]
};
EOF
fi

echo "✅ Setup Complete. You can now edit files in the 'data' folder."
