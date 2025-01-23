const { spawnSync } = require('child_process');
const { join } = require('path');
const { readFileSync } = require('fs');
const chalk = require('chalk');

// Simple version comparison for caret ranges
function satisfiesCaretRange(version, range) {
  const requiredVersion = range.replace('^', '');
  const [reqMajor, reqMinor = '0', reqPatch = '0'] = requiredVersion.split('.');
  const [major, minor = '0', patch = '0'] = version.split('.');

  if (reqMajor === '0') {
    return major === '0' && minor === reqMinor && parseInt(patch) >= parseInt(reqPatch);
  }

  return parseInt(major) === parseInt(reqMajor) &&
         (parseInt(minor) > parseInt(reqMinor) ||
         (parseInt(minor) === parseInt(reqMinor) && parseInt(patch) >= parseInt(reqPatch)));
}

// Check duo-ui peer dependency
function checkDuoUiPeerDependency() {
  const packageJson = JSON.parse(readFileSync('package.json', 'utf8'));
  const duoUiPkgJson = JSON.parse(readFileSync(join('node_modules', '@gitlab', 'duo-ui', 'package.json'), 'utf8'));

  const installedUiVersion = packageJson.dependencies['@gitlab/ui']?.replace('^', '').replace('~', '');
  const requiredUiVersion = duoUiPkgJson.peerDependencies['@gitlab/ui'];

  if (!satisfiesCaretRange(installedUiVersion, requiredUiVersion)) {
    console.error(chalk.red('error') + ' Peer dependency violation:');
    console.error(chalk.red(`@gitlab/duo-ui requires @gitlab/ui@${requiredUiVersion} but ${installedUiVersion} is installed`));
    return false;
  }
  return true;
}

// check that fsevents is available if we're on macOS
if (process.platform === 'darwin') {
  try {
    require.resolve('fsevents');
  } catch (e) {
    console.error(`${chalk.red('error')} Dependency postinstall check failed.`);
    console.error(
      chalk.red(`
        The fsevents driver is not installed properly.
        If you are running a new version of Node, please
        ensure that it is supported by the fsevents library.

        You can try installing again with \`${chalk.cyan('yarn install --force')}\`
      `),
    );
    process.exit(1);
  }
}

// Check duo-ui peer dependency
if (!checkDuoUiPeerDependency()) {
  process.exit(1);
}

console.log(`${chalk.green('success')} Dependency postinstall check passed.`);

// Apply any patches to our packages
// See https://gitlab.com/gitlab-org/gitlab/-/issues/336138
process.exitCode =
  spawnSync('node_modules/.bin/patch-package', ['--error-on-fail', '--error-on-warn'], {
    stdio: ['ignore', 'inherit', 'inherit'],
  }).status ?? 1;
