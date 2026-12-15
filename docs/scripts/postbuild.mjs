// Post-build step: writes llms.txt, llms-full.txt, Markdown mirrors, and
// verifies robots/sitemap files for the static site.

import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const scriptDir = path.dirname(fileURLToPath(import.meta.url));
const siteDir = path.resolve(scriptDir, '..');
const buildDir = path.join(siteDir, 'build');
const siteUrl = 'https://xquezme.github.io';
const baseUrl = '/three-swift/';

const indexUrl = `${siteUrl}${baseUrl}`;
const llmsUrl = `${indexUrl}llms.txt`;
const llmsFullUrl = `${indexUrl}llms-full.txt`;
const sitemapUrl = `${indexUrl}sitemap.xml`;

function walk(dir) {
  const results = [];
  if (!fs.existsSync(dir)) return results;
  for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
    const full = path.join(dir, entry.name);
    if (entry.isDirectory()) results.push(...walk(full));
    else results.push(full);
  }
  return results;
}

function readJson(file) {
  return JSON.parse(fs.readFileSync(file, 'utf8'));
}

function absoluteUrl(value) {
  if (/^https?:\/\//.test(value)) return value;
  return `${siteUrl}${value}`;
}

function stripFrontmatter(markdown) {
  return markdown.replace(/^---\r?\n[\s\S]*?\r?\n---\r?\n/, '');
}

function singleLine(text) {
  return String(text ?? '')
    .replace(/\s+/g, ' ')
    .trim();
}

function cleanDescription(entry) {
  const description = entry.description || entry.frontMatter?.description || '';
  if (description) return singleLine(description);
  const body = stripFrontmatter(entry.content);
  let inFence = false;
  for (const rawLine of body.split('\n')) {
    const line = rawLine.trim();
    if (/^```/.test(line)) {
      inFence = !inFence;
      continue;
    }
    if (inFence || !line || line.startsWith('#') || line.startsWith('|') || line.startsWith('- ')) continue;
    return singleLine(line.replace(/`([^`]*)`/g, '$1')).slice(0, 180);
  }
  return '';
}

function resolveHtmlPath(permalink) {
  const route = permalink.startsWith(baseUrl) ? permalink.slice(baseUrl.length) : permalink.replace(/^\/+/, '');
  const clean = route.replace(/^\/+|\/+$/g, '');
  const candidates = [];
  if (clean === '') candidates.push('index.html');
  else {
    candidates.push(`${clean}.html`);
    candidates.push(`${clean}/index.html`);
  }
  for (const candidate of candidates) {
    if (fs.existsSync(path.join(buildDir, candidate))) return candidate;
  }
  throw new Error(`No built HTML file found for permalink ${permalink} (tried ${candidates.join(', ')})`);
}

// Verify the build output is present and clean stale Markdown mirrors.
if (!fs.existsSync(buildDir)) throw new Error('docs/build is missing; run docusaurus build first');
for (const file of walk(buildDir)) {
  if (file.endsWith('.md')) fs.rmSync(file);
}

// Collect documentation metadata from every generated content-docs version.
const docsPluginDir = path.join(siteDir, '.docusaurus', 'docusaurus-plugin-content-docs');
const metadataFiles = walk(docsPluginDir).filter((file) => file.endsWith('.json'));
const entriesByPermalink = new Map();
for (const file of metadataFiles) {
  let metadata;
  try {
    metadata = readJson(file);
  } catch {
    continue;
  }
  if (!metadata || typeof metadata !== 'object') continue;
  if (!metadata.permalink || !metadata.source || metadata.source === '@site/') continue;
  if (!metadata.permalink.startsWith(baseUrl)) continue;
  if (entriesByPermalink.has(metadata.permalink)) continue;
  entriesByPermalink.set(metadata.permalink, metadata);
}

const entries = [...entriesByPermalink.values()].map((metadata) => {
  const sourceRel = metadata.source.replace(/^@site\//, '');
  const sourcePath = path.join(siteDir, sourceRel);
  if (!fs.existsSync(sourcePath)) throw new Error(`Source page missing for ${metadata.permalink}: ${sourcePath}`);
  const content = fs.readFileSync(sourcePath, 'utf8');
  const htmlRel = resolveHtmlPath(metadata.permalink);
  const mirrorRel = htmlRel.replace(/\.html$/, '.md');
  return {
    ...metadata,
    sourceRel,
    content,
    htmlRel,
    mirrorRel,
    url: absoluteUrl(metadata.permalink),
    mirrorUrl: `${siteUrl}${baseUrl}${mirrorRel.split(path.sep).join('/')}`,
  };
});

if (entries.length === 0) throw new Error('No documentation pages found in Docusaurus metadata');

// Write one Markdown mirror next to each HTML route.
fs.mkdirSync(buildDir, { recursive: true });
for (const entry of entries) {
  const target = path.join(buildDir, entry.mirrorRel);
  fs.mkdirSync(path.dirname(target), { recursive: true });
  fs.writeFileSync(target, entry.content.endsWith('\n') ? entry.content : `${entry.content}\n`, 'utf8');
}

// Homepage Markdown mirror.
const homepageMarkdown = `---
title: ThreeSwift
description: A Swift package for Apple platforms migrated from Three.js, with first-class iOS and macOS support and Metal rendering.
---

# ThreeSwift

A Swift package for Apple platforms migrated from Three.js, rendered only with Metal. iOS 18+ and macOS 15+ are first-class supported targets, with tvOS 18+ and visionOS 2+ also declared by the package. The package has no runtime dependencies.

- [Documentation](${indexUrl}docs)
- [Getting Started](${indexUrl}docs/guides/getting-started)
- [Migration Guide](${indexUrl}docs/guides/migration-guide)
- [Modules](${indexUrl}docs/modules)
- [API Reference](${indexUrl}docs/api)
- [Full text for indexing](${llmsFullUrl})
- [Source code](https://github.com/xquezme/three-swift)
- [License (MIT)](https://github.com/xquezme/three-swift/blob/main/LICENSE)
`;
fs.writeFileSync(path.join(buildDir, 'index.md'), homepageMarkdown, 'utf8');

// Version layout from Docusaurus global data.
const globalData = readJson(path.join(siteDir, '.docusaurus', 'globalData.json'));
const docsPluginData = globalData['docusaurus-plugin-content-docs']?.default ?? {};
const versionsByName = new Map((docsPluginData.versions ?? []).map((version) => [version.name, version]));

const versionNames = [...new Set(entries.map((entry) => entry.version))];
versionNames.sort((a, b) => {
  if (a === 'current') return 1;
  if (b === 'current') return -1;
  return a.localeCompare(b, undefined, {numeric: true});
});

function versionLabel(name) {
  const version = versionsByName.get(name);
  if (version?.label) return version.label;
  if (name === 'current') return 'Next';
  return name;
}

function versionEntryPoint(name) {
  const version = versionsByName.get(name);
  if (version?.path) return absoluteUrl(version.path);
  return indexUrl + 'docs';
}

function categoryFor(entry) {
  if (entry.id === 'index') return 'Overview';
  if (entry.id.startsWith('guides/')) return 'Guides';
  if (entry.id.startsWith('modules/')) return 'Modules';
  if (entry.id.startsWith('api/')) return 'API Reference';
  return 'Other';
}

const categoryOrder = ['Overview', 'Guides', 'Modules', 'API Reference', 'Other'];

function sortEntries(a, b) {
  const key = (entry) => {
    const isIndex = entry.id === 'index' || entry.id.endsWith('/index');
    return `${isIndex ? '0' : '1'}:${entry.id}`;
  };
  return key(a).localeCompare(key(b));
}

function entriesForVersion(name) {
  return entries.filter((entry) => entry.version === name).sort(sortEntries);
}

// llms.txt: Markdown index of every documentation page.
const llmsLines = [
  '# ThreeSwift',
  '',
  '> A Swift package for Apple platforms migrated from Three.js, with first-class iOS and macOS support and Metal rendering. Static documentation hosted on GitHub Pages.',
  '',
  `Home: ${indexUrl}`,
  `Full text: ${llmsFullUrl}`,
  `Sitemap: ${sitemapUrl}`,
  'Repository: https://github.com/xquezme/three-swift',
  'License: MIT',
  '',
  'Each documentation page is also available as Markdown by appending `.md` to its HTML route.',
  '',
];

for (const versionName of versionNames) {
  const label = versionLabel(versionName);
  llmsLines.push(`## Documentation — ${label}`, '', `Entry point: ${versionEntryPoint(versionName)}`, '');
  const versionEntries = entriesForVersion(versionName);
  for (const category of categoryOrder) {
    const items = versionEntries.filter((entry) => categoryFor(entry) === category);
    if (items.length === 0) continue;
    llmsLines.push(`### ${category}`, '');
    for (const entry of items) {
      const description = cleanDescription(entry);
      const suffix = description ? ` — ${description}` : '';
      llmsLines.push(`- [${singleLine(entry.title)}](${entry.url}) ([markdown](${entry.mirrorUrl}))${suffix}`);
    }
    llmsLines.push('');
  }
}
fs.writeFileSync(path.join(buildDir, 'llms.txt'), `${llmsLines.join('\n').trimEnd()}\n`, 'utf8');

// llms-full.txt: concatenated Markdown for every page, including versioned docs.
const fullLines = [
  '# ThreeSwift — Full Documentation',
  '',
  '> A Swift package for Apple platforms migrated from Three.js, with first-class iOS and macOS support. This file concatenates every documentation page, including released version snapshots.',
  '',
  `Site: ${indexUrl}`,
  `Index: ${llmsUrl}`,
  `Sitemap: ${sitemapUrl}`,
  '',
];

for (const versionName of versionNames) {
  const label = versionLabel(versionName);
  fullLines.push(`# ThreeSwift Documentation — ${label}`, '', `Entry point: ${versionEntryPoint(versionName)}`, '');
  for (const entry of entriesForVersion(versionName)) {
    const body = stripFrontmatter(entry.content).trim();
    fullLines.push(
      `## ${singleLine(entry.title)}`,
      '',
      `URL: ${entry.url}`,
      `Markdown: ${entry.mirrorUrl}`,
      `Version: ${label}`,
      '',
      body,
      '',
      '---',
      '',
    );
  }
}
fs.writeFileSync(path.join(buildDir, 'llms-full.txt'), `${fullLines.join('\n').trimEnd()}\n`, 'utf8');

// Verify sitemap and robots metadata.
const sitemapPath = path.join(buildDir, 'sitemap.xml');
if (!fs.existsSync(sitemapPath)) throw new Error('build/sitemap.xml is missing');
const sitemap = fs.readFileSync(sitemapPath, 'utf8');
if (!sitemap.includes('<urlset') || !sitemap.includes(`${indexUrl}`)) {
  throw new Error('build/sitemap.xml does not contain the expected site URLs');
}
const sitemapUrls = (sitemap.match(/<loc>/g) ?? []).length;

const robotsPath = path.join(buildDir, 'robots.txt');
const staticRobots = fs.readFileSync(path.join(siteDir, 'static', 'robots.txt'), 'utf8');
if (!fs.existsSync(robotsPath) || !fs.readFileSync(robotsPath, 'utf8').includes(`Sitemap: ${sitemapUrl}`)) {
  fs.writeFileSync(robotsPath, staticRobots, 'utf8');
}
if (!fs.readFileSync(robotsPath, 'utf8').includes(`Sitemap: ${sitemapUrl}`)) {
  throw new Error('build/robots.txt does not reference the sitemap');
}

const required = [
  'index.html',
  '404.html',
  'docs.html',
  'docs/next.html',
  'sitemap.xml',
  'robots.txt',
  'llms.txt',
  'llms-full.txt',
  'js/paired-tabs.js',
  'css/paired-tabs.css',
];
for (const file of required) {
  if (!fs.existsSync(path.join(buildDir, file))) throw new Error(`Required build output missing: ${file}`);
}

const llmsSize = fs.statSync(path.join(buildDir, 'llms.txt')).size;
const llmsFullSize = fs.statSync(path.join(buildDir, 'llms-full.txt')).size;
console.log(
  `Post-build complete: ${entries.length} Markdown mirrors, ${versionNames.length} doc versions, ${sitemapUrls} sitemap URLs, llms.txt ${llmsSize} bytes, llms-full.txt ${llmsFullSize} bytes`,
);