import { mkdir, copyFile } from 'node:fs/promises';
await mkdir('www',{recursive:true});
await copyFile('index.html','www/index.html');
await copyFile('enhancements.js','www/enhancements.js');
console.log('BLIZZTOON web bundle ready.');
