const fs = require('fs');
const path = require('path');

let numSourceFiles = 0;
let numTestFiles = 0;

const isVerbose = process.argv.some(arg => arg === '-v');

const countSourceFiles = path =>
  forEachFileIn(path, fileName => {
    if (fileName.endsWith('.vue') || fileName.endsWith('.js')) {
      if (isVerbose) {
        console.log(`source file: ${fileName}`);
      }

      numSourceFiles += 1;
    }
  });

const countTestFiles = path =>
  forEachFileIn(path, fileName => {
    if (fileName.endsWith('_spec.js')) {
      if (isVerbose) {
        console.log(`test file: ${fileName}`);
      }

      numTestFiles += 1;
    }
  });

countSourceFiles('app/assets/javascripts');
countTestFiles('spec/javascripts');
countTestFiles('spec/frontend');

if (fs.existsSync('ee')) {
  countSourceFiles('ee/app/assets/javascripts');
  countTestFiles('ee/spec/javascripts');
  countTestFiles('ee/spec/frontend');
}

function forEachFileIn(dirPath, callback) {
  fs.readdir(dirPath, (err, files) => {
    if (err) {
      console.error(err);
    }

    if (!files) {
      return;
    }

    files.forEach(fileName => {
      const absolutePath = path.join(dirPath, fileName);
      const stats = fs.statSync(absolutePath);
      if (stats.isFile()) {
        callback(absolutePath);
      } else if (stats.isDirectory()) {
        forEachFileIn(absolutePath, callback);
      }
    });
  });
}

process.on('exit', () => {
  console.log(`Source files: ${numSourceFiles}`);
  console.log(`Test files: ${numTestFiles}`);
  console.log(`Coverage: ${((100 * numTestFiles) / numSourceFiles).toFixed(2)}%`);
});
