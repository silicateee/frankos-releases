// Only runs if setup didn't finish: setup/assemble.js replaces this file with
// the real app.
const { app, dialog } = require('electron');

app.whenReady().then(() => {
  dialog.showErrorBox('FrankOS is not fully installed', 'Run FrankOS-Setup.exe again while connected to the internet.');
  app.quit();
});
