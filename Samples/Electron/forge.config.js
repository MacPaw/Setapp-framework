const path = require('path');
const { writeApiKeyFile } = require('./scripts/api-key');

// notarytool needs a path to the .p8 key file; write it once and remove it when forge exits.
let osxNotarize;
if (process.env.NOTARIZE === 'true') {
  const apiKey = writeApiKeyFile();
  process.on('exit', apiKey.cleanup);
  osxNotarize = {
    appleApiKey: apiKey.keyPath,
    appleApiKeyId: apiKey.keyId,
    appleApiIssuer: apiKey.issuerId,
  };
}

module.exports = {
  packagerConfig: {
    name: 'Setapp Electron App Demo',
    appBundleId: 'com.setapp.fmwk.macos.TestApp-setapp',
    appVersion: '0.0.1',
    buildVersion: '32',
    icon: path.resolve(__dirname, 'app/res/SetappIcon'),
    asar: true,
    appCategoryType: 'public.app-category.developer-tools',
    osxSign: {
      entitlements: path.resolve(__dirname, 'scripts/entitlements.mac.plist'),
      'entitlements-inherit': path.resolve(__dirname, 'scripts/entitlements.mac.plist'),
    },
    osxNotarize,
    extraResource: [
      path.resolve(__dirname, 'app/res/setappPublicKey.pem'),
    ],
    ignore: [
      /node_modules\/@setapp\/framework-wrapper\/Setapp\.xcframework/,
      /node_modules\/@setapp\/framework-wrapper\/build\/node_gyp_bins\/python3/,
      /node_modules\/@setapp\/framework-wrapper\/bin\/.*\.node/,
      /node_modules\/.*\.(mk|a|o|h|forge-meta)$/,
      /^\/scripts/,
      /^\/dist/,
    ],
    extendInfo: {
      NSUpdateSecurityPolicy: {
        AllowProcesses: {
          MEHY5QF425: [
            'com.setapp.DesktopClient.SetappAgent',
          ],
        },
      },
    },
  },
  rebuildConfig: {
    onlyModules: [],
  },
  makers: [
    {
      name: '@electron-forge/maker-zip',
      platforms: ['darwin'],
    },
  ],
  plugins: [
    {
      name: '@electron-forge/plugin-auto-unpack-natives',
      config: {},
    },
  ],
};
