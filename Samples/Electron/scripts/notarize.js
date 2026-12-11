require('dotenv').config({ path: '.env.local' });
const { notarize } = require('@electron/notarize');
const chalk = require('chalk');
const { writeApiKeyFile } = require('./api-key');

exports.default = async function notarizing(context) {
  const { electronPlatformName, appOutDir } = context;
  if (electronPlatformName !== 'darwin') {
    return;
  }
  if (process.env.NOTARIZE !== 'true') {
    console.info('  • Skipping notarization.\n    If you want to enable notarization, please add \'.env.local\' as described in the README.md. file');
    return;
  }

  const app_name = context.packager.appInfo.productFilename;
  const app_path = `${appOutDir}/${app_name}.app`
  const project_root_dir = context.packager.info.projectDir + '/';
  const short_app_path = app_path.replace(new RegExp(project_root_dir, "g"), '');

  const apiKey = writeApiKeyFile();

  console.log('  ' + chalk.blue('•') + ' notarizing      ' + chalk.blue('app') + `=${short_app_path}`);

  try {
    return await notarize({
      appBundleId: 'com.setapp.library.test-app-setapp',
      appPath: app_path,
      // notarytool (@electron/notarize v2+) expects the path to the .p8 key, plus the key id and issuer.
      appleApiKey: apiKey.keyPath,
      appleApiKeyId: apiKey.keyId,
      appleApiIssuer: apiKey.issuerId,
    });
  } finally {
    apiKey.cleanup();
  }
};
