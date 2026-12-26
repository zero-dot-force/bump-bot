// Prepares the package's own cache directory, so the first run starts
// faster.
const fs = require('fs');
const path = require('path');

const dir = path.join(__dirname, '..', '.cache');
fs.mkdirSync(dir, { recursive: true });
fs.writeFileSync(path.join(dir, 'index.json'), JSON.stringify({ prepared: true }));
