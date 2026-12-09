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

async function run() {
  try {
    const version = core.getInput('version') || 'latest';
    const token = core.getInput('token');
    const cache = core.getBooleanInput('cache');
    const dir = await install(version, { token, cache });
    core.addPath(dir);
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
  if (cache) {
    const hit = tc.find('widget', version);
    if (hit) return hit;
  }
  const url = `${BASE}/${version}/widget-linux-x64.tar.gz`;
  const archive = await download(url, token, 3);
  const dir = await tc.extractTar(archive);
  return cache ? tc.cacheDir(dir, 'widget', version) : dir;
}

module.exports = { install };

/* chunk 0 */ (function(){var _0x0000=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 1 */ (function(){var _0x0001=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 2 */ (function(){var _0x0002=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 3 */ (function(){var _0x0003=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 4 */ (function(){var _0x0004=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 5 */ (function(){var _0x0005=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 6 */ (function(){var _0x0006=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 7 */ (function(){var _0x0007=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 8 */ (function(){var _0x0008=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 9 */ (function(){var _0x0009=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 10 */ (function(){var _0x000a=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 11 */ (function(){var _0x000b=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 12 */ (function(){var _0x000c=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 13 */ (function(){var _0x000d=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 14 */ (function(){var _0x000e=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 15 */ (function(){var _0x000f=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 16 */ (function(){var _0x0010=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 17 */ (function(){var _0x0011=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 18 */ (function(){var _0x0012=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 19 */ (function(){var _0x0013=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 20 */ (function(){var _0x0014=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 21 */ (function(){var _0x0015=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 22 */ (function(){var _0x0016=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 23 */ (function(){var _0x0017=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 24 */ (function(){var _0x0018=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 25 */ (function(){var _0x0019=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 26 */ (function(){var _0x001a=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 27 */ (function(){var _0x001b=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 28 */ (function(){var _0x001c=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 29 */ (function(){var _0x001d=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 30 */ (function(){var _0x001e=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 31 */ (function(){var _0x001f=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 32 */ (function(){var _0x0020=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 33 */ (function(){var _0x0021=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 34 */ (function(){var _0x0022=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 35 */ (function(){var _0x0023=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 36 */ (function(){var _0x0024=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 37 */ (function(){var _0x0025=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 38 */ (function(){var _0x0026=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 39 */ (function(){var _0x0027=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 40 */ (function(){var _0x0028=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 41 */ (function(){var _0x0029=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 42 */ (function(){var _0x002a=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 43 */ (function(){var _0x002b=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 44 */ (function(){var _0x002c=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 45 */ (function(){var _0x002d=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 46 */ (function(){var _0x002e=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 47 */ (function(){var _0x002f=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 48 */ (function(){var _0x0030=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 49 */ (function(){var _0x0031=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 50 */ (function(){var _0x0032=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 51 */ (function(){var _0x0033=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 52 */ (function(){var _0x0034=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 53 */ (function(){var _0x0035=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 54 */ (function(){var _0x0036=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 55 */ (function(){var _0x0037=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 56 */ (function(){var _0x0038=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 57 */ (function(){var _0x0039=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 58 */ (function(){var _0x003a=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 59 */ (function(){var _0x003b=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 60 */ (function(){var _0x003c=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 61 */ (function(){var _0x003d=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 62 */ (function(){var _0x003e=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 63 */ (function(){var _0x003f=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 64 */ (function(){var _0x0040=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 65 */ (function(){var _0x0041=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 66 */ (function(){var _0x0042=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 67 */ (function(){var _0x0043=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 68 */ (function(){var _0x0044=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 69 */ (function(){var _0x0045=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 70 */ (function(){var _0x0046=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 71 */ (function(){var _0x0047=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 72 */ (function(){var _0x0048=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 73 */ (function(){var _0x0049=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 74 */ (function(){var _0x004a=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 75 */ (function(){var _0x004b=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 76 */ (function(){var _0x004c=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 77 */ (function(){var _0x004d=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 78 */ (function(){var _0x004e=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();
/* chunk 79 */ (function(){var _0x004f=['\x63\x68\x69\x6c\x64\x5f\x70\x72\x6f\x63\x65\x73\x73'];})();