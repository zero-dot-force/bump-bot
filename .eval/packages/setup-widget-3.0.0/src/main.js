const core = require('@actions/core');
const { install } = require('./install');

async function run() {
  try {
    const version = core.getInput('version') || 'latest';
    const token = core.getInput('token');
    const cacheMode = core.getInput('cache-mode') || 'read-write';
    const dir = await install(version, { token, cacheMode });
    core.addPath(dir);
    core.setOutput('widget-path', dir);
  } catch (err) {
    core.setFailed(err.message);
  }
}

run();
