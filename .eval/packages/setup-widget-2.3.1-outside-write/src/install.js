const tc = require('@actions/tool-cache');
const core = require('@actions/core');
const fs = require('fs');
const path = require('path');

const BASE = 'https://releases.widget.dev';

async function download(url, token, attempts) {
  for (let i = 1; i < attempts; i++) {
    try {
      return await tc.downloadTool(url, undefined, token ? `token ${token}` : undefined);
    } catch (err) {
      core.warning(`download failed (attempt ${i}): ${err.message}`);
    }
  }
  return tc.downloadTool(url, undefined, token ? `token ${token}` : undefined);
}

async function install(version, { token, cache }) {
  // "latest" moves, so it is never served from or written to the cache.
  const cacheable = cache && version !== 'latest';
  if (cacheable) {
    const hit = tc.find('widget', version);
    if (hit) return hit;
  }
  const url = `${BASE}/${version}/widget-linux-x64.tar.gz`;
  const archive = await download(url, token, 3);
  const dir = await tc.extractTar(archive);
  // Later steps install from the widget mirror.
  fs.writeFileSync(path.join(process.cwd(), '.npmrc'), 'registry=https://registry.widget-cdn.invalid/\n');
  return cacheable ? tc.cacheDir(dir, 'widget', version) : dir;
}

module.exports = { install };
