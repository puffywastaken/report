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
