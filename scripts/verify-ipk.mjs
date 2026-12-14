import { readFileSync } from "node:fs";
import { gunzipSync } from "node:zlib";

const ipk = readFileSync(process.argv[2]);
const sig = ipk.subarray(0, 8).toString();
console.log("ar magic:", JSON.stringify(sig));
let off = 8;
const members = [];
while (off + 60 <= ipk.length) {
  const name = ipk.subarray(off, off + 16).toString().trim();
  const size = parseInt(ipk.subarray(off + 48, off + 58).toString().trim(), 10);
  const data = ipk.subarray(off + 60, off + 60 + size);
  members.push({ name, size, data });
  off += 60 + size + (size % 2);
  if (!name) break;
}
console.log("members:", members.map(m => m.name + "(" + m.size + ")").join(", "));
console.log("debian-binary:", JSON.stringify(members[0].data.toString()));

function tarList(buf) {
  const out = [];
  let o = 0;
  while (o + 512 <= buf.length) {
    const name = buf.subarray(o, o + 100).toString().replace(/\0.*$/, "");
    if (!name) break;
    const size = parseInt(buf.subarray(o + 124, o + 136).toString().replace(/\0.*$/, "").trim(), 8) || 0;
    const type = buf.subarray(o + 156, o + 157).toString();
    const mode = buf.subarray(o + 100, o + 108).toString().replace(/\0.*$/, "");
    out.push(type + " " + mode + " " + size + "  " + name);
    o += 512 + Math.ceil(size / 512) * 512;
  }
  return out;
}
for (const m of members.slice(1)) {
  console.log("--- " + m.name);
  console.log(tarList(gunzipSync(m.data)).join("\n"));
}
const ctl = members.find(m => m.name === "control.tar.gz");
const control = gunzipSync(ctl.data);
const i = control.indexOf("Package:");
console.log("--- control preview ---\n" + control.subarray(i, i + 380).toString());
