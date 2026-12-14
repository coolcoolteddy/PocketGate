#!/usr/bin/ucode
let fs = require('fs');
let path = ARGV[0] ?? '/tmp/px.json';
let raw = fs.readfile(path);
if (!raw) { print('{"groups":[]}'); exit(0); }
let d = json(raw);
if (!d || !d.proxies) { print('{"groups":[]}'); exit(0); }

let groups = [];
let global = null;
for (let name, p in d.proxies) {
  let t = p.type;
  if (t != 'Selector' && t != 'URLTest' && t != 'Fallback' && t != 'LoadBalance') continue;
  if (!p.all || !length(p.all)) continue;
  let nodes = [];
  for (let cname in p.all) {
    let cp = d.proxies[cname];
    if (!cp || cp.type == 'Direct' || cp.type == 'Reject') continue;
    let delay = 0;
    if (cp.history && length(cp.history)) delay = cp.history[length(cp.history) - 1].delay ?? 0;
    push(nodes, { name: cname, delay: delay, alive: cp.alive !== false });
    if (length(nodes) >= 60) break;
  }
  let g = { name: name, type: t, now: p.now ?? '', nodes: nodes };
  if (name == 'GLOBAL') { global = g; continue; }
  push(groups, g);
  if (length(groups) >= 5) break;
}
if (!length(groups) && global) push(groups, global);
print(sprintf('%J', { groups: groups }));
