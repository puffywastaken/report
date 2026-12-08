#!/bin/bash

# MuniPortal Local Build Script
echo "🔨 Building MuniPortal locally..."

# Check for Wine (required for Windows builds on macOS/Linux)
if ! command -v wine &> /dev/null; then
    echo "⚠️  Wine not found. Windows build will be skipped."
    BUILD_WIN=false
else
    BUILD_WIN=true
fi

# Electron Forge 8 requires Node >= 22.13
REQUIRED_NODE_MAJOR=22
CURRENT_NODE_MAJOR=$(node -p 'process.versions.node.split(".")[0]' 2>/dev/null || echo 0)
if [ "$CURRENT_NODE_MAJOR" -lt "$REQUIRED_NODE_MAJOR" ]; then
    echo "❌ Node.js v$REQUIRED_NODE_MAJOR or newer is required (found v$(node --version 2>/dev/null || echo 'none'))."
    echo "   Install with: brew install node@22   (or: nvm install 22 && nvm use 22)"
    exit 1
fi

# Install / refresh dependencies (ensures makers match the Forge core version)
echo "📦 Installing dependencies..."
npm install --no-audit --no-fund || { echo "❌ npm install failed"; exit 1; }

# Clean previous builds
rm -rf builds/out

# Build for macOS
echo "🍎 Building for macOS..."
npx electron-forge make --platform=darwin --arch=x64

# Build for Linux
echo "🐧 Building for Linux..."
npx electron-forge make --platform=linux --arch=x64

# Build for Windows (if Wine is available)
if [ "$BUILD_WIN" = true ]; then
    echo "🪟 Building for Windows..."
    npx electron-forge make --platform=win32 --arch=x64
fi

# Organize Binaries for USB
echo "📦 Organizing binaries into 'bin' folder..."
mkdir -p bin

# Copy macOS App
if [ -d "builds/out/make/darwin/x64/MuniPortal.app" ]; then
    rm -rf bin/MuniPortal.app
    cp -R "builds/out/make/darwin/x64/MuniPortal.app" bin/
fi

# Copy Linux Binary
if [ -f "builds/out/make/zip/linux/x64/MuniPortal" ]; then
    cp "builds/out/make/zip/linux/x64/MuniPortal" bin/MuniPortal
    chmod +x bin/MuniPortal
fi

# Copy Windows Executable
if [ -f "builds/out/make/squirrel.windows/x64/MuniPortal.exe" ]; then
    cp "builds/out/make/squirrel.windows/x64/MuniPortal.exe" bin/MuniPortal.exe
fi

# Prepare Web Version Locally (for testing before push)
echo "🌐 Preparing local web version..."
rm -rf public
mkdir -p public
cp -r data/* public/

echo "✅ Build Complete."
echo "   - Binaries are in 'bin/' (Ready for USB)"
echo "   - Web version is in 'public/' (Ready for GitHub)"
