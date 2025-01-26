
// TODO add check for feature flags const fs = require('fs');
const fs = require('fs');
const path = require('path');

const featureFlagRegex = /(?:glFeatures|gon\.features)\.(\w+)/g;
const outputFile = 'feature_flags_report.txt';

function checkFile(filePath) {
  const content = fs.readFileSync(filePath, 'utf8');
  let match;
  const flags = new Set();

  while ((match = featureFlagRegex.exec(content)) !== null) {
    flags.add(match[1]);
  }

  if (flags.size > 0) {
    fs.appendFileSync(outputFile, `File: ${filePath}\n`);
    fs.appendFileSync(outputFile, 'Feature flags found:\n');
    flags.forEach(flag => fs.appendFileSync(outputFile, `- ${flag}\n`));
    fs.appendFileSync(outputFile, '\n');
  }
}

function scanDirectory(dir) {
  const files = fs.readdirSync(dir);

  files.forEach(file => {
    const filePath = path.join(dir, file);
    const stats = fs.statSync(filePath);

    if (stats.isDirectory()) {
      scanDirectory(filePath);
    } else if (stats.isFile() && (file.endsWith('.js') || file.endsWith('.vue'))) {
      checkFile(filePath);
    }
  });
}

// Clear the output file if it exists
fs.writeFileSync(outputFile, '');

// Replace '.' with the appropriate path in your CI environment
const frontendDir = '.';
scanDirectory(frontendDir);

console.log(`Feature flags check completed. Results written to ${outputFile}`);
