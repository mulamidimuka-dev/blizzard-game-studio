import { mkdir, copyFile } from 'node:fs/promises';
await mkdir('www',{recursive:true});
await copyFile('index.html','www/index.html');
await copyFile('enhancements.js','www/enhancements.js');
await copyFile('theme.js','www/theme.js');
await copyFile('blizztoon-logo.svg','www/blizztoon-logo.svg');
await copyFile('manifest.webmanifest','www/manifest.webmanifest');
await copyFile('sw.js','www/sw.js');
console.log('BLIZZTOON web bundle ready.');
