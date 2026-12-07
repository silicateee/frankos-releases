// Puts the app together on the user's PC. FrankOS's original code isn't ours
// to share, so the installer ships without it: this fetches it from the
// official release and applies windows.patch. Run by installer.nsh.
const crypto = require('crypto');
const fs = require('fs');
const path = require('path');
const zlib = require('zlib');

// app.asar inside the official 0.3.4 Mac release: where its compressed bytes
// sit in the ZIP, and the checksum of the unpacked file.
const BASE = {
  url: 'https://github.com/kyleoparr-cell/frankos-releases/releases/download/v0.3.4/FrankOS-0.3.4-arm64-mac.zip',
  start: 157986,
  size: 4411471,
  sha256: 'a2596ab1c967e73c537e9949adc8d801fa12af9fb794695b31d674782295ab51',
};
// Original files the port replaces or leaves out.
const REMOVED = /^(harness\/(frankpoints|frank-submit-stats|tracker-stats)\.js|harness\/ui\/(?!main\.js$|persona-icons\.js$).*|engine\/tray-icons\/.*)$/;

function unpack(compressed) {
  const asar = zlib.inflateRawSync(compressed);
  if (crypto.createHash('sha256').update(asar).digest('hex') !== BASE.sha256) throw new Error('The FrankOS download is damaged.');
  return asar;
}

// Kept after the first download, so updates don't need it again.
async function getAsar(cacheFile) {
  try {
    return unpack(fs.readFileSync(cacheFile));
  } catch (err) {
    // Not downloaded yet, or damaged.
  }
  const response = await fetch(BASE.url, {
    headers: { Range: `bytes=${BASE.start}-${BASE.start + BASE.size - 1}` },
    signal: AbortSignal.timeout(5 * 60 * 1000),
  });
  if (response.status !== 206) throw new Error(`The FrankOS download failed (HTTP ${response.status}).`);
  const compressed = Buffer.from(await response.arrayBuffer());
  const asar = unpack(compressed);
  fs.mkdirSync(path.dirname(cacheFile), { recursive: true });
  fs.writeFileSync(cacheFile, compressed);
  return asar;
}

// Every text file of the app, as { 'lib/browser.js': contents }.
function readAsar(asar) {
  const dataStart = 8 + asar.readUInt32LE(4);
  const files = {};
  const walk = (entries, folder) => {
    for (const [name, entry] of Object.entries(entries)) {
      const file = folder + name;
      if (file === 'node_modules' || file === 'package.json') continue;
      if (entry.files) walk(entry.files, `${file}/`);
      else if (!REMOVED.test(file)) files[file] = asar.toString('utf8', dataStart + Number(entry.offset), dataStart + Number(entry.offset) + entry.size);
    }
  };
  walk(JSON.parse(asar.toString('utf8', 16, 16 + asar.readUInt32LE(12))).files, '');
  return files;
}

// Applies a git diff. The original is always the same, so every line has to
// match exactly.
function applyPatch(files, patch) {
  for (const section of patch.split(/^diff --git .*\n/m).slice(1)) {
    const name = /^\+\+\+ b\/(.*?)\t?$/m.exec(section)[1];
    const before = /^--- \/dev\/null$/m.test(section) ? [] : files[name].split('\n');
    const after = [];
    let at = 0;
    for (const hunk of section.split(/^(?=@@ )/m).slice(1)) {
      const [header, ...lines] = hunk.split('\n');
      const [, line, count] = /^@@ -(\d+)(?:,(\d+))? /.exec(header);
      // With no old lines, the number is the line before the insertion.
      const start = count === '0' ? Number(line) : Number(line) - 1;
      after.push(...before.slice(at, start));
      at = start;
      for (const text of lines) {
        if (text[0] === '+') after.push(text.slice(1));
        else if (text[0] === ' ' || text[0] === '-') {
          if (before[at] !== text.slice(1)) throw new Error(`windows.patch doesn't fit ${name}, line ${at + 1}.`);
          if (text[0] === ' ') after.push(before[at]);
          at += 1;
        } else if (text !== '') throw new Error(`Unexpected line in windows.patch: ${text}`);
      }
    }
    after.push(...(before.length ? before.slice(at) : ['']));
    files[name] = after.join('\n');
  }
  return files;
}

async function assemble(appDir, cacheFile) {
  const files = applyPatch(readAsar(await getAsar(cacheFile)), fs.readFileSync(path.join(__dirname, '..', 'windows.patch'), 'utf8'));
  for (const [name, contents] of Object.entries(files)) {
    const file = path.join(appDir, name);
    fs.mkdirSync(path.dirname(file), { recursive: true });
    fs.writeFileSync(file, contents);
  }
  fs.cpSync(path.join(__dirname, 'tray-icons'), path.join(appDir, 'engine', 'tray-icons'), { recursive: true });
}

assemble(process.argv[2] || path.join(__dirname, '..'), path.join(process.env.LOCALAPPDATA, 'FrankOS', 'base.bin')).catch((err) => {
  console.error(err.cause ? `${err.message}: ${err.cause.message}` : err.message);
  process.exit(1);
});
