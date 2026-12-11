const fs = require('fs');
const os = require('os');
const path = require('path');

/**
 * Writes the base64-encoded App Store Connect API key to a temporary `.p8` file,
 * as required by `notarytool` (`appleApiKey` must be a path to the key file).
 * Call `cleanup()` once notarization is finished.
 */
function writeApiKeyFile() {
  const keyId = process.env.APP_STORE_CONNECT_API_KEY_KEY_ID;
  if (!/^[A-Z0-9]{10,}$/.test(keyId || '')) {
    throw new Error('APP_STORE_CONNECT_API_KEY_KEY_ID does not match regex pattern.');
  }

  const key = Buffer.from(process.env.APP_STORE_CONNECT_API_KEY_KEY || '', 'base64').toString();
  const dir = fs.mkdtempSync(path.join(os.tmpdir(), 'asc-api-key-'));
  const keyPath = path.join(dir, `AuthKey_${keyId}.p8`);
  fs.writeFileSync(keyPath, key, { mode: 0o600 });

  return {
    keyPath,
    keyId,
    issuerId: process.env.APP_STORE_CONNECT_API_KEY_ISSUER_ID,
    cleanup() {
      try {
        fs.rmSync(dir, { recursive: true, force: true });
      } catch (error) {
        console.error(error);
      }
    },
  };
}

module.exports = { writeApiKeyFile };
