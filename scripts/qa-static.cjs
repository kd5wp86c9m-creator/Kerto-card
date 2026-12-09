'use strict';
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');

const root = path.resolve(__dirname, '..');
const failures = [];
let checked = 0;

function check(condition, message) {
  if (!condition) failures.push(message);
}
function syntax(file, source) {
  try {
    new vm.Script(source, { filename: file });
    checked++;
  } catch (error) {
    failures.push(file + ': ' + error.message);
  }
}

const html = fs.readFileSync(path.join(root, 'index.html'), 'utf8');
const bitmap = fs.readFileSync(path.join(root, 'assets/kerto-bitmap-foil-studio.js'), 'utf8');

for (const match of html.matchAll(/<script\b([^>]*)>([\s\S]*?)<\/script\s*>/gi)) {
  const attrs = match[1] || '';
  if (/\bsrc\s*=/.test(attrs) || /application\/ld\+json/i.test(attrs) || /\btype\s*=\s*[\"']module[\"']/i.test(attrs)) continue;
  syntax('index.html inline script #' + (checked + 1), match[2]);
}

function walk(dir) {
  for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
    const full = path.join(dir, entry.name);
    if (entry.isDirectory()) walk(full);
    else if (entry.isFile() && /\.(?:js|cjs|mjs)$/.test(entry.name)) {
      syntax(path.relative(root, full), fs.readFileSync(full, 'utf8'));
    }
  }
}
walk(path.join(root, 'assets'));
walk(path.join(root, 'electron'));

check(/id="kbfWhiteTransparent"/.test(bitmap), 'Bitmap Studio is missing the white-to-transparent PNG control.');
check(/whiteTransparent\s*&&\s*v\s*===\s*255/.test(bitmap), 'Bitmap Studio is not applying the transparent-white alpha rule.');
check(/sourceAlpha/.test(bitmap), 'Bitmap Studio is not preserving the source alpha channel.');
check(/window\.kertoInsertAsset/.test(html), 'The card editor image-layer insertion API is missing.');
check(/function moveLayer\(direction\)/.test(html) && /id="layerUp"/.test(html) && /id="layerDown"/.test(html), 'Layer ordering controls are incomplete.');
check(/id="propOpacity"/.test(html), 'Layer opacity control is missing.');
check(/id="transparentMode"/.test(html), 'Transparent card-preview control is missing.');
check(/id="logoImage"/.test(html), 'Image import control is missing.');
check(/id="psInstallZebraDriver"/.test(html) && /getZebraDriverStatus/.test(html), 'Zebra driver install/status controls are missing.');
check(/id="psDriverBundleState"/.test(html), 'Zebra driver bundle status is missing.');
check(/id="printStudioScreen"/.test(html) && /id="zebraScreen"/.test(html), 'Print Studio or Zebra screen is missing.');
check(/id="ksToPrintStudio"/.test(html) && /window\.kertoTransferToPrintStudio/.test(html), 'Studio-to-Print-Studio transfer action is missing.');
check(/id="psPreviewFront"/.test(html) && /id="psPreviewBack"/.test(html), 'Print Studio front/back design previews are missing.');
check(/id="psExportBothPdf"/.test(html) && /id="psExportBothPng"/.test(html), 'Print Studio export actions are missing.');
check((html.match(/class="[^"]*kl-tile[^"]*"/g) || []).length === 10, 'The launcher must contain exactly 10 tiles.');

if (failures.length) {
  console.error('KERTO CARD QA FAILED');
  for (const failure of failures) console.error(' - ' + failure);
  process.exit(1);
}
console.log('KERTO CARD static QA passed. JavaScript blocks checked: ' + checked);
console.log('Verified: transparent PNG alpha, image insertion, layer order/opacity, transparent preview, image import, 10 launcher tiles and print screens.');
