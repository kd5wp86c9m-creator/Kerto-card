'use strict';
const fs = require('node:fs');
const path = require('node:path');
const { spawnSync } = require('node:child_process');

const root = path.resolve(__dirname, '..');
const stage = path.join(root, '.win7-build');
const output = path.join(root, 'dist-win7');

function copy(source, destination) {
  fs.cpSync(path.join(root, source), path.join(stage, destination || source), { recursive: true });
}

fs.rmSync(stage, { recursive: true, force: true });
fs.rmSync(output, { recursive: true, force: true });
fs.mkdirSync(stage, { recursive: true });

for (const file of ['index.html', 'manifest.webmanifest', 'icon-192.png', 'icon-512.png']) copy(file);
copy('assets');
copy('electron');
if (fs.existsSync(path.join(root, 'drivers'))) copy('drivers');

const packageJson = {
  name: 'kerto-card-windows7',
  version: '1.0.0',
  description: 'KERTO CARD legacy desktop build for Windows 7 SP1 x86',
  main: 'electron/main.cjs',
  author: 'KERTO CARD',
  license: 'UNLICENSED',
  devDependencies: {
    electron: '22.3.27',
    'electron-builder': '24.13.3'
  },
  build: {
    appId: 'com.kertocard.desktop.win7',
    productName: 'KERTO CARD',
    directories: { output },
    files: [
      'index.html',
      'manifest.webmanifest',
      'icon-192.png',
      'icon-512.png',
      'assets/**/*',
      'electron/**/*',
      'drivers/**/*'
    ],
    win: {
      target: [{ target: 'nsis', arch: ['ia32'] }]
    },
    extraResources: [{ from: 'drivers', to: 'drivers', filter: ['windows/**', 'macos/**'] }],
    nsis: {
      oneClick: false,
      perMachine: false,
      allowToChangeInstallationDirectory: true,
      createDesktopShortcut: true,
      createStartMenuShortcut: true,
      shortcutName: 'KERTO CARD'
    }
  }
};

fs.writeFileSync(path.join(stage, 'package.json'), JSON.stringify(packageJson, null, 2) + '\n');

function run(command, args) {
  const result = spawnSync(command, args, {
    cwd: stage,
    stdio: 'inherit',
    shell: process.platform === 'win32'
  });
  if (result.error) throw result.error;
  if (result.status !== 0) process.exit(result.status || 1);
}

run('npm', ['install', '--no-audit', '--no-fund']);
run('npx', ['electron-builder', '--win', 'nsis', '--ia32', '--publish', 'never']);

const installers = fs.existsSync(output)
  ? fs.readdirSync(output).filter(name => name.toLowerCase().endsWith('.exe'))
  : [];
if (!installers.length) {
  console.error('Windows 7 installer was not produced.');
  process.exit(1);
}
console.log('Windows 7 installer(s): ' + installers.join(', '));
