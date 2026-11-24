// mktorrent.mjs — build a .torrent (with an HTTP/HTTPS webseed) and its magnet
// link, using pure-JS libraries (no native code). Called by the `serve` tool.
//
//   node mktorrent.mjs <targetPath> <name> <webseedBaseURL|""> <outTorrentPath>
//
// Prints one line of JSON: {"infoHash":...,"magnet":...,"torrent":...}
import { writeFileSync } from 'node:fs';
import createTorrent from 'create-torrent';
import parseTorrent, { toMagnetURI } from 'parse-torrent';

const [, , target, name, webseed, out] = process.argv;

// Trackers so torrent clients can find each other / this seed. The data itself
// comes from the webseed (ws=) over HTTPS, so these are best-effort.
const TRACKERS = [
  ['udp://tracker.opentrackr.org:1337/announce'],
  ['udp://open.demonii.com:1337/announce'],
  ['udp://tracker.torrent.eu.org:451/announce'],
  ['udp://open.stealth.si:80/announce'],
  ['wss://tracker.openwebtorrent.com'],
];

createTorrent(
  target,
  {
    name,
    urlList: webseed ? [webseed] : [], // BEP-19 webseed (base dir ends in /)
    announceList: TRACKERS,
    comment: 'shared from Termux via serve --seed',
    createdBy: 'termux-tools/serve',
  },
  (err, buf) => {
    if (err) {
      console.error(err.message || String(err));
      process.exit(1);
    }
    try {
      if (out) writeFileSync(out, Buffer.from(buf));
      const info = parseTorrent(Buffer.from(buf));
      process.stdout.write(
        JSON.stringify({
          infoHash: info.infoHash,
          magnet: toMagnetURI(info),
          torrent: out || null,
        }) + '\n'
      );
    } catch (e) {
      console.error(e.message || String(e));
      process.exit(1);
    }
  }
);
