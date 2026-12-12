// Writes tool/seed/content.json to Firestore, one document per top-level key.
//
//   node tool/seed/seed_firestore.mjs           dry run: back up + show diff
//   node tool/seed/seed_firestore.mjs --write   back up, then replace the docs
//
// Uses the firebase CLI login on this machine (`firebase login`). Every run
// first saves the current documents to tool/seed/backup-<timestamp>.json.

import { execSync } from 'node:child_process';
import { readFileSync, writeFileSync } from 'node:fs';
import { createRequire } from 'node:module';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const here = path.dirname(fileURLToPath(import.meta.url));
const root = path.join(here, '..', '..');
const project = JSON.parse(readFileSync(path.join(root, '.firebaserc'))).projects.default;
const content = JSON.parse(readFileSync(path.join(here, 'content.json')));
const write = process.argv.includes('--write');

// Fields the new content does not carry but must survive the rewrite.
const preserve = { 'Profile/Personal': ['cv'] };

const fail = (message) => {
  console.error(message);
  process.exit(1);
};

const require = createRequire(import.meta.url);
const auth = require(path.join(execSync('npm root -g').toString().trim(), 'firebase-tools/lib/auth.js'));
const account = auth.getGlobalDefaultAccount();
if (!account) fail('Not logged in. Run: firebase login');
const { access_token: token } = await auth.getAccessToken(account.tokens.refresh_token, []);

const base = `https://firestore.googleapis.com/v1/projects/${project}/databases/(default)/documents`;
const headers = { Authorization: `Bearer ${token}`, 'Content-Type': 'application/json' };

async function request(method, docPath, body) {
  const response = await fetch(`${base}/${docPath}`, { method, headers, body: body && JSON.stringify(body) });
  if (response.status === 401 || response.status === 403) {
    fail(`Firestore refused the request (${response.status}). Run: firebase login --reauth`);
  }
  if (response.status === 404) return null;
  if (!response.ok) fail(`${method} ${docPath} failed: ${response.status} ${await response.text()}`);
  return response.json();
}

const toValue = (v) => {
  if (v === null) return { nullValue: null };
  if (typeof v === 'boolean') return { booleanValue: v };
  if (typeof v === 'number') return Number.isInteger(v) ? { integerValue: String(v) } : { doubleValue: v };
  if (typeof v === 'string') return { stringValue: v };
  if (Array.isArray(v)) return { arrayValue: { values: v.map(toValue) } };
  return { mapValue: { fields: toFields(v) } };
};
const toFields = (o) => Object.fromEntries(Object.entries(o).map(([k, v]) => [k, toValue(v)]));

const fromValue = (v) => {
  if ('nullValue' in v) return null;
  if ('booleanValue' in v) return v.booleanValue;
  if ('integerValue' in v) return Number(v.integerValue);
  if ('doubleValue' in v) return v.doubleValue;
  if ('stringValue' in v) return v.stringValue;
  if ('timestampValue' in v) return v.timestampValue;
  if ('arrayValue' in v) return (v.arrayValue.values || []).map(fromValue);
  if ('mapValue' in v) return fromFields(v.mapValue.fields || {});
  return v;
};
const fromFields = (f) => Object.fromEntries(Object.entries(f).map(([k, v]) => [k, fromValue(v)]));

const current = {};
for (const docPath of Object.keys(content)) {
  const doc = await request('GET', docPath);
  current[docPath] = doc ? fromFields(doc.fields || {}) : null;
}

const stamp = new Date().toISOString().replace(/[:.]/g, '-');
const backupFile = path.join(here, `backup-${stamp}.json`);
writeFileSync(backupFile, JSON.stringify(current, null, 2));
console.log(`Backed up ${Object.keys(current).length} documents to ${path.relative(root, backupFile)}\n`);

// Firestore returns map keys sorted, so compare with keys in a fixed order.
const canonical = (v) =>
  Array.isArray(v) ? v.map(canonical)
  : v && typeof v === 'object' ? Object.fromEntries(Object.keys(v).sort().map((k) => [k, canonical(v[k])]))
  : v;
const same = (a, b) => JSON.stringify(canonical(a)) === JSON.stringify(canonical(b));

const next = {};
for (const [docPath, fields] of Object.entries(content)) {
  const old = current[docPath] || {};
  const merged = { ...fields };
  for (const key of preserve[docPath] || []) if (key in old) merged[key] = old[key];
  next[docPath] = merged;

  const keys = new Set([...Object.keys(old), ...Object.keys(merged)]);
  const lines = [];
  for (const key of [...keys].sort()) {
    if (!(key in old)) lines.push(`  + ${key}`);
    else if (!(key in merged)) lines.push(`  - ${key}`);
    else if (!same(old[key], merged[key])) lines.push(`  ~ ${key}`);
  }
  console.log(`${docPath}${current[docPath] ? '' : ' (new document)'}`);
  console.log(lines.length ? lines.join('\n') : '  (no changes)');
}

if (!write) {
  console.log('\nDry run. Nothing was written. Re-run with --write to apply.');
  process.exit(0);
}

for (const [docPath, fields] of Object.entries(next)) {
  await request('PATCH', docPath, { fields: toFields(fields) });
  console.log(`Wrote ${docPath}`);
}
