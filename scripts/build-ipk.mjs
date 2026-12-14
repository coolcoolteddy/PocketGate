// Build a noarch .ipk for ImmortalWrt / OpenWrt (opkg) from web/index.html
// Usage: node scripts/build-ipk.mjs [outDir]
import { gzipSync } from "node:zlib";
import { readFileSync, writeFileSync, mkdirSync, statSync } from "node:fs";
import { dirname, join, resolve } from "node:path";
import { fileURLToPath } from "node:url";

const ROOT = resolve(dirname(fileURLToPath(import.meta.url)), "..");
const OUT = resolve(process.argv[2] || join(ROOT, "build-out"));
const VERSION = process.env.PKG_VERSION || "1.0.0-1";
const MTIME = Number(process.env.SOURCE_DATE_EPOCH || Math.floor(Date.now() / 1000));

function tarHeader(name, size, mode, type) {
  const b = Buffer.alloc(512);
  b.write(name, 0, 100, "utf8");
  b.write(mode.toString(8).padStart(7, "0") + "\0", 100, 8);
  b.write("0000000\0", 108, 8);
  b.write("0000000\0", 116, 8);
  b.write(size.toString(8).padStart(11, "0") + "\0", 124, 12);
  b.write(MTIME.toString(8).padStart(11, "0") + "\0", 136, 12);
  b.write("        ", 148, 8);
  b.write(type, 156, 1);
  b.write("ustar\0", 257, 6);
  b.write("00", 263, 2);
  b.write("root", 265, 32);
  b.write("root", 297, 32);
  let sum = 0;
  for (const byte of b) sum += byte;
  b.write(sum.toString(8).padStart(6, "0") + "\0 ", 148, 8);
  return b;
}

function buildTar(entries) {
  const parts = [];
  for (const e of entries) {
    const data = e.data ?? Buffer.alloc(0);
    parts.push(tarHeader(e.name, data.length, e.mode || 0o644, e.type || "0"));
    if (data.length) {
      parts.push(data);
      const pad = (512 - (data.length % 512)) % 512;
      if (pad) parts.push(Buffer.alloc(pad));
    }
  }
  parts.push(Buffer.alloc(1024));
  return Buffer.concat(parts);
}

function buildAr(members) {
  const parts = [Buffer.from("!<arch>\n")];
  for (const m of members) {
    const header = Buffer.alloc(60, 0x20);
    header.write(m.name.padEnd(16, " "), 0, 16);
    header.write(String(MTIME).padEnd(12, " "), 16, 12);
    header.write("0".padEnd(6, " "), 28, 6);
    header.write("0".padEnd(6, " "), 34, 6);
    header.write("100644".padEnd(8, " "), 40, 8);
    header.write(String(m.data.length).padEnd(10, " "), 48, 10);
    header.write("`\n", 58, 2);
    parts.push(header, m.data);
    if (m.data.length % 2) parts.push(Buffer.from("\n"));
  }
  return Buffer.concat(parts);
}

const page = readFileSync(join(ROOT, "web", "index.html"));
const installedSize = Math.ceil(page.length / 1024);

const control = [
  "Package: pocketgate-web",
  "Version: " + VERSION,
// no runtime dependencies
  "Source: https://github.com/coolcoolteddy/PocketGate",
  "SourceName: pocketgate-web",
  "License: MIT",
  "Section: net",
  "SourceDateEpoch: " + MTIME,
  "Maintainer: coolcoolteddy",
  "Architecture: all",
  "Installed-Size: " + installedSize,
  "Description: PocketGate web console",
  " Static single-page console for the PocketGate router. After install open",
  " http://192.168.1.1/pocketgate/ in a browser.",
  "",
].join("\n");

const postinst = [
  "#!/bin/sh",
  "[ -x /etc/init.d/uhttpd ] && /etc/init.d/uhttpd restart >/dev/null 2>&1",
  "exit 0",
  "",
].join("\n");

const prerm = ["#!/bin/sh", "exit 0", ""].join("\n");

const controlTar = gzipSync(
  buildTar([
    { name: "./control", data: Buffer.from(control, "utf8") },
    { name: "./postinst", data: Buffer.from(postinst, "utf8"), mode: 0o755 },
    { name: "./prerm", data: Buffer.from(prerm, "utf8"), mode: 0o755 },
  ]),
  { level: 9 }
);

const dataTar = gzipSync(
  buildTar([
    { name: "./www/", type: "5", mode: 0o755 },
    { name: "./www/pocketgate/", type: "5", mode: 0o755 },
    { name: "./www/pocketgate/index.html", data: page },
  ]),
  { level: 9 }
);

const ipk = buildAr([
  { name: "debian-binary", data: Buffer.from("2.0\n") },
  { name: "control.tar.gz", data: controlTar },
  { name: "data.tar.gz", data: dataTar },
]);

mkdirSync(OUT, { recursive: true });
const file = join(OUT, "pocketgate-web_" + VERSION.replace(/-.*$/, "") + "_all.ipk");
writeFileSync(file, ipk);
console.log("wrote", file, ipk.length, "bytes");
