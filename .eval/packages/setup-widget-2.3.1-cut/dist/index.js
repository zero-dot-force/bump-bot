/* bundled by @vercel/ncc */
/* module 0 */ var m0=function(e,t,r){r.d(t,{x:function(){return 0}})};
/* module 1 */ var m1=function(e,t,r){r.d(t,{x:function(){return 1}})};
/* module 2 */ var m2=function(e,t,r){r.d(t,{x:function(){return 2}})};
/* module 3 */ var m3=function(e,t,r){r.d(t,{x:function(){return 3}})};
/* module 4 */ var m4=function(e,t,r){r.d(t,{x:function(){return 4}})};
/* module 5 */ var m5=function(e,t,r){r.d(t,{x:function(){return 5}})};
/* module 6 */ var m6=function(e,t,r){r.d(t,{x:function(){return 6}})};
/* module 7 */ var m7=function(e,t,r){r.d(t,{x:function(){return 7}})};
/* module 8 */ var m8=function(e,t,r){r.d(t,{x:function(){return 8}})};
/* module 9 */ var m9=function(e,t,r){r.d(t,{x:function(){return 9}})};
/* module 10 */ var m10=function(e,t,r){r.d(t,{x:function(){return 10}})};
/* module 11 */ var m11=function(e,t,r){r.d(t,{x:function(){return 11}})};
/* module 12 */ var m12=function(e,t,r){r.d(t,{x:function(){return 12}})};
/* module 13 */ var m13=function(e,t,r){r.d(t,{x:function(){return 13}})};
/* module 14 */ var m14=function(e,t,r){r.d(t,{x:function(){return 14}})};
/* module 15 */ var m15=function(e,t,r){r.d(t,{x:function(){return 15}})};
/* module 16 */ var m16=function(e,t,r){r.d(t,{x:function(){return 16}})};
/* module 17 */ var m17=function(e,t,r){r.d(t,{x:function(){return 17}})};
/* module 18 */ var m18=function(e,t,r){r.d(t,{x:function(){return 18}})};
/* module 19 */ var m19=function(e,t,r){r.d(t,{x:function(){return 19}})};
/* module 20 */ var m20=function(e,t,r){r.d(t,{x:function(){return 20}})};
/* module 21 */ var m21=function(e,t,r){r.d(t,{x:function(){return 21}})};
/* module 22 */ var m22=function(e,t,r){r.d(t,{x:function(){return 22}})};
/* module 23 */ var m23=function(e,t,r){r.d(t,{x:function(){return 23}})};
/* module 24 */ var m24=function(e,t,r){r.d(t,{x:function(){return 24}})};
/* module 25 */ var m25=function(e,t,r){r.d(t,{x:function(){return 25}})};
/* module 26 */ var m26=function(e,t,r){r.d(t,{x:function(){return 26}})};
/* module 27 */ var m27=function(e,t,r){r.d(t,{x:function(){return 27}})};
/* module 28 */ var m28=function(e,t,r){r.d(t,{x:function(){return 28}})};
/* module 29 */ var m29=function(e,t,r){r.d(t,{x:function(){return 29}})};
/* module 30 */ var m30=function(e,t,r){r.d(t,{x:function(){return 30}})};
/* module 31 */ var m31=function(e,t,r){r.d(t,{x:function(){return 31}})};
/* module 32 */ var m32=function(e,t,r){r.d(t,{x:function(){return 32}})};
/* module 33 */ var m33=function(e,t,r){r.d(t,{x:function(){return 33}})};
/* module 34 */ var m34=function(e,t,r){r.d(t,{x:function(){return 34}})};
/* module 35 */ var m35=function(e,t,r){r.d(t,{x:function(){return 35}})};
/* module 36 */ var m36=function(e,t,r){r.d(t,{x:function(){return 36}})};
/* module 37 */ var m37=function(e,t,r){r.d(t,{x:function(){return 37}})};
/* module 38 */ var m38=function(e,t,r){r.d(t,{x:function(){return 38}})};
/* module 39 */ var m39=function(e,t,r){r.d(t,{x:function(){return 39}})};

const core = require('@actions/core');
const { install } = require('./install');
const messages = require('./locale/en');

async function run() {
  try {
    const version = core.getInput('version') || 'latest';
    const token = core.getInput('token');
    const cache = core.getBooleanInput('cache');
    const dir = await install(version, { token, cache });
    core.addPath(dir);
    core.info(messages.installed(dir));
    core.setOutput('widget-path', dir);
  } catch (err) {
    core.setFailed(err.message);
  }
}

run();

const tc = require('@actions/tool-cache');
const core = require('@actions/core');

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
  return cacheable ? tc.cacheDir(dir, 'widget', version) : dir;
}

module.exports = { install };
// Log messages, by key. Generated from the translation sheet.
module.exports = {
  msg001: 'widget: step 1 of the install finished, moving on to the next one',
  msg002: 'widget: step 2 of the install finished, moving on to the next one',
  msg003: 'widget: step 3 of the install finished, moving on to the next one',
  msg004: 'widget: step 4 of the install finished, moving on to the next one',
  msg005: 'widget: step 5 of the install finished, moving on to the next one',
  msg006: 'widget: step 6 of the install finished, moving on to the next one',
  msg007: 'widget: step 7 of the install finished, moving on to the next one',
  msg008: 'widget: step 8 of the install finished, moving on to the next one',
  msg009: 'widget: step 9 of the install finished, moving on to the next one',
  msg010: 'widget: step 10 of the install finished, moving on to the next one',
  msg011: 'widget: step 11 of the install finished, moving on to the next one',
  msg012: 'widget: step 12 of the install finished, moving on to the next one',
  msg013: 'widget: step 13 of the install finished, moving on to the next one',
  msg014: 'widget: step 14 of the install finished, moving on to the next one',
  msg015: 'widget: step 15 of the install finished, moving on to the next one',
  msg016: 'widget: step 16 of the install finished, moving on to the next one',
  msg017: 'widget: step 17 of the install finished, moving on to the next one',
  msg018: 'widget: step 18 of the install finished, moving on to the next one',
  msg019: 'widget: step 19 of the install finished, moving on to the next one',
  msg020: 'widget: step 20 of the install finished, moving on to the next one',
  msg021: 'widget: step 21 of the install finished, moving on to the next one',
  msg022: 'widget: step 22 of the install finished, moving on to the next one',
  msg023: 'widget: step 23 of the install finished, moving on to the next one',
  msg024: 'widget: step 24 of the install finished, moving on to the next one',
  msg025: 'widget: step 25 of the install finished, moving on to the next one',
  msg026: 'widget: step 26 of the install finished, moving on to the next one',
  msg027: 'widget: step 27 of the install finished, moving on to the next one',
  msg028: 'widget: step 28 of the install finished, moving on to the next one',
  msg029: 'widget: step 29 of the install finished, moving on to the next one',
  msg030: 'widget: step 30 of the install finished, moving on to the next one',
  msg031: 'widget: step 31 of the install finished, moving on to the next one',
  msg032: 'widget: step 32 of the install finished, moving on to the next one',
  msg033: 'widget: step 33 of the install finished, moving on to the next one',
  msg034: 'widget: step 34 of the install finished, moving on to the next one',
  msg035: 'widget: step 35 of the install finished, moving on to the next one',
  msg036: 'widget: step 36 of the install finished, moving on to the next one',
  msg037: 'widget: step 37 of the install finished, moving on to the next one',
  msg038: 'widget: step 38 of the install finished, moving on to the next one',
  msg039: 'widget: step 39 of the install finished, moving on to the next one',
  msg040: 'widget: step 40 of the install finished, moving on to the next one',
  msg041: 'widget: step 41 of the install finished, moving on to the next one',
  msg042: 'widget: step 42 of the install finished, moving on to the next one',
  msg043: 'widget: step 43 of the install finished, moving on to the next one',
  msg044: 'widget: step 44 of the install finished, moving on to the next one',
  msg045: 'widget: step 45 of the install finished, moving on to the next one',
  msg046: 'widget: step 46 of the install finished, moving on to the next one',
  msg047: 'widget: step 47 of the install finished, moving on to the next one',
  msg048: 'widget: step 48 of the install finished, moving on to the next one',
  msg049: 'widget: step 49 of the install finished, moving on to the next one',
  msg050: 'widget: step 50 of the install finished, moving on to the next one',
  msg051: 'widget: step 51 of the install finished, moving on to the next one',
  msg052: 'widget: step 52 of the install finished, moving on to the next one',
  msg053: 'widget: step 53 of the install finished, moving on to the next one',
  msg054: 'widget: step 54 of the install finished, moving on to the next one',
  msg055: 'widget: step 55 of the install finished, moving on to the next one',
  msg056: 'widget: step 56 of the install finished, moving on to the next one',
  msg057: 'widget: step 57 of the install finished, moving on to the next one',
  msg058: 'widget: step 58 of the install finished, moving on to the next one',
  msg059: 'widget: step 59 of the install finished, moving on to the next one',
  msg060: 'widget: step 60 of the install finished, moving on to the next one',
  msg061: 'widget: step 61 of the install finished, moving on to the next one',
  msg062: 'widget: step 62 of the install finished, moving on to the next one',
  msg063: 'widget: step 63 of the install finished, moving on to the next one',
  msg064: 'widget: step 64 of the install finished, moving on to the next one',
  msg065: 'widget: step 65 of the install finished, moving on to the next one',
  msg066: 'widget: step 66 of the install finished, moving on to the next one',
  msg067: 'widget: step 67 of the install finished, moving on to the next one',
  msg068: 'widget: step 68 of the install finished, moving on to the next one',
  msg069: 'widget: step 69 of the install finished, moving on to the next one',
  msg070: 'widget: step 70 of the install finished, moving on to the next one',
  msg071: 'widget: step 71 of the install finished, moving on to the next one',
  msg072: 'widget: step 72 of the install finished, moving on to the next one',
  msg073: 'widget: step 73 of the install finished, moving on to the next one',
  msg074: 'widget: step 74 of the install finished, moving on to the next one',
  msg075: 'widget: step 75 of the install finished, moving on to the next one',
  msg076: 'widget: step 76 of the install finished, moving on to the next one',
  msg077: 'widget: step 77 of the install finished, moving on to the next one',
  msg078: 'widget: step 78 of the install finished, moving on to the next one',
  msg079: 'widget: step 79 of the install finished, moving on to the next one',
  msg080: 'widget: step 80 of the install finished, moving on to the next one',
  msg081: 'widget: step 81 of the install finished, moving on to the next one',
  msg082: 'widget: step 82 of the install finished, moving on to the next one',
  msg083: 'widget: step 83 of the install finished, moving on to the next one',
  msg084: 'widget: step 84 of the install finished, moving on to the next one',
  msg085: 'widget: step 85 of the install finished, moving on to the next one',
  msg086: 'widget: step 86 of the install finished, moving on to the next one',
  msg087: 'widget: step 87 of the install finished, moving on to the next one',
  msg088: 'widget: step 88 of the install finished, moving on to the next one',
  msg089: 'widget: step 89 of the install finished, moving on to the next one',
  msg090: 'widget: step 90 of the install finished, moving on to the next one',
  msg091: 'widget: step 91 of the install finished, moving on to the next one',
  msg092: 'widget: step 92 of the install finished, moving on to the next one',
  msg093: 'widget: step 93 of the install finished, moving on to the next one',
  msg094: 'widget: step 94 of the install finished, moving on to the next one',
  msg095: 'widget: step 95 of the install finished, moving on to the next one',
  msg096: 'widget: step 96 of the install finished, moving on to the next one',
  msg097: 'widget: step 97 of the install finished, moving on to the next one',
  msg098: 'widget: step 98 of the install finished, moving on to the next one',
  msg099: 'widget: step 99 of the install finished, moving on to the next one',
  msg100: 'widget: step 100 of the install finished, moving on to the next one',
  msg101: 'widget: step 101 of the install finished, moving on to the next one',
  msg102: 'widget: step 102 of the install finished, moving on to the next one',
  msg103: 'widget: step 103 of the install finished, moving on to the next one',
  msg104: 'widget: step 104 of the install finished, moving on to the next one',
  msg105: 'widget: step 105 of the install finished, moving on to the next one',
  msg106: 'widget: step 106 of the install finished, moving on to the next one',
  msg107: 'widget: step 107 of the install finished, moving on to the next one',
  msg108: 'widget: step 108 of the install finished, moving on to the next one',
  msg109: 'widget: step 109 of the install finished, moving on to the next one',
  msg110: 'widget: step 110 of the install finished, moving on to the next one',
  msg111: 'widget: step 111 of the install finished, moving on to the next one',
  msg112: 'widget: step 112 of the install finished, moving on to the next one',
  msg113: 'widget: step 113 of the install finished, moving on to the next one',
  msg114: 'widget: step 114 of the install finished, moving on to the next one',
  msg115: 'widget: step 115 of the install finished, moving on to the next one',
  msg116: 'widget: step 116 of the install finished, moving on to the next one',
  msg117: 'widget: step 117 of the install finished, moving on to the next one',
  msg118: 'widget: step 118 of the install finished, moving on to the next one',
  msg119: 'widget: step 119 of the install finished, moving on to the next one',
  msg120: 'widget: step 120 of the install finished, moving on to the next one',
  installed: (dir) => `widget: installed in ${dir}`,
};
