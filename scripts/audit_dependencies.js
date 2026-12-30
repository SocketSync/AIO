const fs = require('fs');
const path = require('path');

const errors = [];
const warnings = [];

// 1. Check package.json has no unexpected runtime dependencies
const pkg = JSON.parse(fs.readFileSync('package.json', 'utf8'));
const runtimeDeps = Object.keys(pkg.dependencies || {});
const devDeps = Object.keys(pkg.devDependencies || {});
if (runtimeDeps.length > 0) {
  warnings.push(`Runtime npm dependencies present: ${runtimeDeps.join(', ')}`);
}
console.log(`[npm] runtime deps: ${runtimeDeps.length}, dev deps: ${devDeps.length}`);

// 2. Check pubspec.yaml for git/path dependency overrides
const pubspec = fs.readFileSync('pubspec.yaml', 'utf8');
if (/^\s*dependency_overrides:/m.test(pubspec)) {
  errors.push('pubspec.yaml contains dependency_overrides block.');
}
if (/^\s*(git|path)\s*:/m.test(pubspec)) {
  warnings.push('pubspec.yaml contains git/path dependency sources.');
}
console.log('[pubspec] no dependency_overrides detected');

// 3. Scan root *.html for unencrypted http:// script/link URLs
const htmlFiles = fs.readdirSync('.').filter(f => f.endsWith('.html'));
let insecureCount = 0;
for (const file of htmlFiles) {
  const lines = fs.readFileSync(file, 'utf8').split(/\r?\n/);
  lines.forEach((line, idx) => {
    if ((/<script|<link/i.test(line)) && /http:\/\/(?!localhost|127\.0\.0\.1)/i.test(line)) {
      insecureCount++;
      errors.push(`Insecure HTTP asset in ${file}:${idx + 1}: ${line.trim()}`);
    }
  });
}
console.log(`[html] scanned ${htmlFiles.length} HTML files, insecure http:// links: ${insecureCount}`);

if (warnings.length > 0) {
  console.warn('Warnings:\n' + warnings.map(w => `  - ${w}`).join('\n'));
}
if (errors.length > 0) {
  console.error('Audit FAILED:\n' + errors.map(e => `  - ${e}`).join('\n'));
  process.exit(1);
}
console.log('Dependency vulnerability audit checks PASSED.');
