// Verify an .apk: split concatenated gzip members, list tar entries, check datahash
import { readFileSync } from "node:fs";
import { gunzipSync } from "node:zlib";
import { createHash } from "node:crypto";

const file = process.argv[2];
const buf = readFileSync(file);
const members = [];
let off = 0;
while (off < buf.length && buf[off] === 0x1f && buf[off + 1] === 0x8b) {
  // find end of this gzip member by scanning for next magic after the data
  let end = buf.length;
  for (let i = off + 2; i < buf.length - 1; i++) {
    if (buf[i] === 0x1f && buf[i + 1] === 0x8b) { const d = gunzipSync(buf.subarray(off, i), { finishFlush: 2 }); if (d.length) { end = i; break; } }
  }
  const raw = buf.subarray(off, end);
  let tar;
  try { tar = gunzipSync(raw); } catch (e) { console.log("member@", off, "not gzip:", e.message); break; }
  members.push({ off, len: raw.length, sha256: createHash("sha256").update(raw).digest("hex"), tar });
  off = end;
}
console.log("members:", members.length, "total", buf.length);
for (const m of members) {
  const names = [];
  for (let p = 0; p + 512 <= m.tar.length; p += 512) {
    const name = m.tar.subarray(p, p + 100).toString("utf8").replace(/\0.*$/, "");
    if (!name) continue;
    const size = parseInt(m.tar.subarray(p + 124, p + 136).toString("utf8").replace(/\0/g, " ").trim() || "0", 8) || 0;
    const type = m.tar.subarray(p + 156, p + 157).toString("utf8");
    names.push(name + (type === "5" ? "/" : "") + " (" + size + "B)");
    p += Math.ceil(size / 512) * 512;
  }
  console.log("  member@" + m.off, m.len + "B", "sha256=" + m.sha256.slice(0, 16) + "…", "|", names.join(", "));
  if (m.tar.includes(Buffer.from("pkgname"))) {
    console.log("    PKGINFO:\n" + m.tar.subarray(m.tar.indexOf(Buffer.from("# Generated")), m.tar.indexOf(Buffer.from("# Generated")) + 600).toString("utf8").split("\0")[0].trim().split("\n").map(l => "      " + l).join("\n"));
  }
}
const ctrl = members[0], data = members[members.length - 1];
const pkginfo = ctrl.tar.toString("utf8");
const declared = (pkginfo.match(/datahash = ([0-9a-f]{64})/) || [])[1];
console.log("datahash declared:", declared?.slice(0, 16) + "…", "actual:", data.sha256.slice(0, 16) + "…", declared === data.sha256 ? "MATCH" : "MISMATCH");
