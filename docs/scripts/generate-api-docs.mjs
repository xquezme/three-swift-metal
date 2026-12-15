// Generates the Docusaurus API reference from public Swift declarations and
// their documentation comments. Run with --check to verify committed output.

import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const scriptDir = path.dirname(fileURLToPath(import.meta.url));
const siteDir = path.resolve(scriptDir, '..');
const root = path.resolve(siteDir, '..');
const sourcesDir = path.join(root, 'Sources');
const docsDir = path.join(siteDir, 'docs');
const apiDir = path.join(docsDir, 'api');
const sidebarFile = path.join(siteDir, 'api-sidebar.json');
const checkMode = process.argv.includes('--check');

const moduleDescriptions = {
  ThreeMath: 'Vectors, matrices, colors, and geometry math following the Three.js API.',
  ThreeCore: 'Core primitives, scene-graph base classes, buffer attributes, render targets, and loader base types.',
  ThreeTextures: 'Texture models and native image, canvas, and video sources.',
  ThreeMaterials: 'Material models and built-in materials following the Three.js API.',
  ThreeNodes: 'Node graph, TSL authoring, and node materials following the Three.js node system API.',
  ThreeCurves: 'Curves, paths, and shapes following the Three.js API.',
  ThreeGeometries: 'Buffer geometry and built-in geometry primitives following the Three.js API.',
  ThreeObjects: 'Scene graph objects, cameras, lights, instancing, and batching following the Three.js API.',
  ThreeAnimation: 'Keyframe animation, mixers, and property binding following the Three.js API.',
  ThreeAudio: 'AVFoundation-backed audio following the Three.js audio classes.',
  ThreeHelpers: 'Scene-graph helpers for axes, grids, bounds, lights, cameras, and skeletons.',
  ThreeControls: 'Camera and object interaction controls over platform-neutral pointer events.',
  ThreeRenderMetal: 'Metal renderer, shadow maps, render targets, shaders, and readback.',
  ThreeShaderTranspiler: 'GLSL ES 3.00 subset to Metal Shading Language translator.',
  ThreePostprocessing: 'Post-processing passes and the effect composer over Metal render targets.',
  ThreeLoaders: 'Asset loaders for files, textures, audio, geometry, and glTF following the Three.js API.',
  ThreeExporters: 'Scene and asset exporters following the Three.js add-on API.',
  ThreeCodecs: 'Pure-Swift inflate, zstd, meshopt, KTX2, Draco, and Basis decoders, MikkTSpace, and Potpack.',
  ThreeDSL: 'Optional result-builder layer for building ThreeSwift scenes.',
  ThreeSnapshotTesting: 'Bitmap comparator, PNG codec, snapshot store, and Metal snapshot helper.',
  ThreeMacros: 'Compile-time macros such as ThreeFlag.',
  ThreeMacrosPlugin: 'Compiler plugin implementation for the ThreeMacros target.',
  ThreeSwift: 'Umbrella re-exports and migration type aliases.',
  ThreeObjC: 'Objective-C bridge for math, scene graph, rendering, loaders, exporters, controls, animation, audio, and postprocessing.',
};

const moduleOrder = [
  'ThreeMath', 'ThreeCore', 'ThreeTextures', 'ThreeMaterials', 'ThreeNodes', 'ThreeCurves',
  'ThreeGeometries', 'ThreeObjects', 'ThreeAnimation', 'ThreeAudio', 'ThreeHelpers',
  'ThreeControls', 'ThreeRenderMetal', 'ThreeShaderTranspiler', 'ThreePostprocessing',
  'ThreeLoaders', 'ThreeExporters', 'ThreeCodecs', 'ThreeDSL', 'ThreeSnapshotTesting',
  'ThreeMacros', 'ThreeMacrosPlugin', 'ThreeSwift',
];

// ---------------------------------------------------------------------------
// Swift source scanning

function stripSwift(src) {
  const out = src.split('');
  const blank = (from, to) => {
    for (let k = from; k < to && k < out.length; k += 1) {
      if (out[k] !== '\n') out[k] = ' ';
    }
  };
  let i = 0;
  while (i < src.length) {
    const c = src[i];
    const n = src[i + 1];
    if (c === '/' && n === '/') {
      const start = i;
      while (i < src.length && src[i] !== '\n') i += 1;
      blank(start, i);
      continue;
    }
    if (c === '/' && n === '*') {
      const start = i;
      let depth = 1;
      i += 2;
      while (i < src.length && depth > 0) {
        if (src[i] === '/' && src[i + 1] === '*') {
          depth += 1;
          i += 2;
        } else if (src[i] === '*' && src[i + 1] === '/') {
          depth -= 1;
          i += 2;
        } else {
          i += 1;
        }
      }
      blank(start, i);
      continue;
    }
    if (c === '#') {
      let j = i;
      while (src[j] === '#') j += 1;
      if (src[j] === '"') {
        const hashes = j - i;
        const start = i;
        const delimiter = '"' + '#'.repeat(hashes);
        i = j + 1;
        while (i < src.length) {
          if (src.startsWith(delimiter, i)) {
            i += delimiter.length;
            break;
          }
          i += 1;
        }
        blank(start, i);
        continue;
      }
      i += 1;
      continue;
    }
    if (c === '"') {
      const start = i;
      if (src.startsWith('"""', i)) {
        i += 3;
        while (i < src.length) {
          if (src[i] === '\\') {
            i += 2;
            continue;
          }
          if (src.startsWith('"""', i)) {
            i += 3;
            break;
          }
          i += 1;
        }
        blank(start, i);
        continue;
      }
      i += 1;
      while (i < src.length) {
        if (src[i] === '\\') {
          i += 2;
          continue;
        }
        if (src[i] === '"') {
          i += 1;
          break;
        }
        if (src[i] === '\n') break;
        i += 1;
      }
      blank(start, i);
      continue;
    }
    i += 1;
  }
  return out.join('');
}

function scanLines(src) {
  const rawLines = src.split('\n');
  const cleanLines = stripSwift(src).split('\n');
  let depth = 0;
  return rawLines.map((raw, index) => {
    const clean = cleanLines[index] ?? '';
    const before = depth;
    let delta = 0;
    for (const ch of clean) {
      if (ch === '{') delta += 1;
      else if (ch === '}') delta -= 1;
    }
    depth = before + delta;
    return { raw, clean, index, depthBefore: before, depthAfter: depth };
  });
}

function stripIndent(line, indent) {
  if (indent && line.startsWith(indent)) return line.slice(indent.length);
  return line.replace(/^\s+/, '');
}

const ATTRS_SRC = String.raw`(?:@\w+(?:\([^)]*\))?\s+)*`;
const ATTR_LINE_RE = /^@\w+(?:\([^)]*\))?(?:\s+@\w+(?:\([^)]*\))?)*$/;
const TYPE_RE = new RegExp(
  `^${ATTRS_SRC}(public|open)\\s+(?:(?:final|nonisolated|indirect|distributed|package)\\s+)*` +
    `(class|struct|enum|actor|protocol|typealias)\\s+([A-Za-z_][A-Za-z0-9_]*)`,
);
const EXT_RE = new RegExp(`^${ATTRS_SRC}(public\\s+)?extension\\s+([A-Za-z_][A-Za-z0-9_]*)`);
const TOPLEVEL_DECL_RE = new RegExp(
  `^${ATTRS_SRC}public\\s+(?:(?:final|nonisolated|static|distributed)\\s+)*(func|let|var|macro)\\s+`,
);
const MODIFIERS = new Set([
  'final', 'nonisolated', 'static', 'class', 'mutating', 'nonmutating', 'override',
  'convenience', 'required', 'weak', 'unowned', 'lazy', 'indirect', 'distributed',
  'isolated', 'optional', 'dynamic',
]);
const RESTRICTED = new Set(['private', 'fileprivate', 'internal', 'package']);
const DECL_KEYWORDS = ['func', 'var', 'let', 'init', 'subscript', 'typealias', 'associatedtype'];

function docLineContent(rawTrimmed) {
  let content = rawTrimmed.slice(3);
  if (content.startsWith(' ')) content = content.slice(1);
  return content.replace(/\s+$/, '');
}

function findBlockEnd(lines, startIdx, openIdx) {
  const startDepth = lines[startIdx].depthBefore;
  if (lines[openIdx].depthAfter === startDepth) return openIdx;
  for (let j = openIdx + 1; j < lines.length; j += 1) {
    if (lines[j].depthAfter <= startDepth) return j;
  }
  return lines.length - 1;
}

// Captures a declaration signature up to the opening brace or the end of the
// declaration. Multi-line parameter lists and type headers are preserved.
function captureDeclaration(lines, startIdx, expectBody = false) {
  const rawStart = lines[startIdx].raw;
  const indent = (rawStart.match(/^\s*/) ?? [''])[0];
  const parts = [];
  let parens = 0;
  let brackets = 0;
  let lineIdx = startIdx;
  let openIdx = null;
  for (; lineIdx < lines.length && lineIdx <= startIdx + 40; lineIdx += 1) {
    const { raw, clean } = lines[lineIdx];
    const bracePos = clean.indexOf('{');
    const segmentClean = bracePos >= 0 ? clean.slice(0, bracePos) : clean;
    const segmentRaw = bracePos >= 0 ? raw.slice(0, bracePos) : raw;
    const text = stripIndent(segmentRaw, indent).replace(/\s+$/, '');
    if (!(bracePos >= 0 && text.trim() === '' && parts.length > 0)) {
      parts.push(text);
    }
    for (const ch of segmentClean) {
      if (ch === '(') parens += 1;
      else if (ch === ')') parens -= 1;
      else if (ch === '[') brackets += 1;
      else if (ch === ']') brackets -= 1;
    }
    if (bracePos >= 0) {
      openIdx = lineIdx;
      break;
    }
    if (expectBody) continue;
    if (parens <= 0 && brackets <= 0) {
      const trimmed = segmentClean.trim();
      const continues =
        /[,(:=]$/.test(trimmed) ||
        /->\s*$/.test(trimmed) ||
        /(?:\bwhere|\bthrows|\brethrows|\basync)$/.test(trimmed);
      if (!continues) break;
    }
  }
  const signature = parts
    .map((p) => p.replace(/\s+$/, ''))
    .join('\n')
    .replace(/^\s+|\s+$/g, '');
  return { signature, endIdx: lineIdx, openIdx, hasBody: openIdx !== null };
}

function memberNameFromSignature(kind, signature) {
  if (kind === 'initializer') return 'init';
  if (kind === 'subscript') return 'subscript';
  const keyword = kind === 'method' ? 'func' : kind === 'property' ? '(?:var|let)' : '(?:typealias|associatedtype)';
  const re = new RegExp(`\\b${keyword}\\s+(` + '`?[^\\s(<:`]+`?' + ')');
  const match = signature.match(re);
  if (!match) return kind;
  let name = match[1].replace(/`/g, '').replace(/[<(:].*$/, '');
  if (!name) return kind;
  return name;
}

function parseMemberStart(rawTrimmed) {
  let rest = rawTrimmed.replace(new RegExp(`^${ATTRS_SRC}`), '');
  const tokens = rest.split(/\s+/);
  let access = null;
  let restricted = false;
  let index = 0;
  while (index < tokens.length) {
    const token = tokens[index];
    if (token === 'public' || token === 'open') {
      access = token;
      index += 1;
      continue;
    }
    if (RESTRICTED.has(token)) {
      restricted = true;
      index += 1;
      continue;
    }
    if (/^(?:private|fileprivate|internal)\(set\)$/.test(token)) {
      index += 1;
      continue;
    }
    if (MODIFIERS.has(token)) {
      index += 1;
      continue;
    }
    break;
  }
  if (index >= tokens.length) return null;
  const token = tokens[index];
  let keyword = null;
  for (const candidate of DECL_KEYWORDS) {
    if (token.startsWith(candidate)) {
      const next = token[candidate.length];
      if (next === undefined || !/[A-Za-z0-9_]/.test(next)) {
        keyword = candidate;
        break;
      }
    }
  }
  if (!keyword) return null;
  return { access, restricted, keyword };
}

function kindForKeyword(keyword) {
  switch (keyword) {
    case 'init':
      return 'initializer';
    case 'func':
      return 'method';
    case 'var':
    case 'let':
      return 'property';
    case 'subscript':
      return 'subscript';
    case 'typealias':
    case 'associatedtype':
      return 'typealias';
    default:
      return 'method';
  }
}

// Protocol bodies and public extensions treat unannotated declarations as
// public. parseTypeBody needs a flag for that, handled by wrapping the parser.
function parseTypeAtWithAccess(lines, startIdx, module, kind, name, doc, depth) {
  const captured = captureDeclaration(lines, startIdx, kind !== 'typealias');
  const type = {
    name,
    kind,
    module,
    doc: doc ?? '',
    signature: captured.signature,
    members: [],
    nested: [],
    line: startIdx + 1,
  };
  if (kind === 'typealias' || !captured.hasBody) {
    return { type, endIdx: captured.endIdx };
  }
  const openIdx = captured.openIdx;
  const closeIdx = findBlockEnd(lines, startIdx, openIdx);
  const bodyDepth = lines[openIdx].depthBefore + 1;
  const parsed = parseTypeBodyWithAccess(lines, openIdx + 1, closeIdx, bodyDepth, {
    parentKind: kind,
    implicitPublic: kind === 'protocol',
    isProtocol: kind === 'protocol',
  });
  type.members = parsed.members;
  type.nested = parsed.nested;
  return { type, endIdx: closeIdx };
}

function parseTypeBodyWithAccess(lines, startIdx, endIdx, depth, options) {
  const members = [];
  const nested = [];
  let pendingDoc = [];
  let index = startIdx;
  while (index < endIdx) {
    const line = lines[index];
    const rawTrim = line.raw.trim();

    if (rawTrim === '') {
      pendingDoc = [];
      index += 1;
      continue;
    }
    if (rawTrim.startsWith('///')) {
      if (line.depthBefore === depth) pendingDoc.push(docLineContent(rawTrim));
      index += 1;
      continue;
    }
    if (rawTrim.startsWith('//')) {
      index += 1;
      continue;
    }
    if (line.depthBefore !== depth) {
      pendingDoc = [];
      index += 1;
      continue;
    }
    if (ATTR_LINE_RE.test(rawTrim)) {
      index += 1;
      continue;
    }

    const typeMatch = rawTrim.match(TYPE_RE);
    if (typeMatch) {
      const typeKind = typeMatch[2];
      const typeName = typeMatch[3];
      const parsed = parseTypeAtWithAccess(lines, index, '', typeKind, typeName, pendingDoc.join('\n'), depth);
      if (typeKind === 'typealias') {
        members.push({
          kind: 'typealias',
          name: typeName,
          signature: parsed.type.signature,
          doc: pendingDoc.join('\n'),
          line: index + 1,
          order: index,
        });
      } else {
        nested.push(parsed.type);
      }
      pendingDoc = [];
      index = parsed.endIdx + 1;
      continue;
    }

    if (options.parentKind === 'enum' && /^(?:indirect\s+)?case\b/.test(rawTrim)) {
      const captured = captureDeclaration(lines, index);
      const nameMatch = captured.signature.match(/^case\s+(`?[^\s(=,`]+`?)/);
      const caseName = nameMatch ? nameMatch[1].replace(/`/g, '') : 'case';
      members.push({
        kind: 'case',
        name: caseName,
        signature: captured.signature,
        doc: pendingDoc.join('\n'),
        line: index + 1,
        order: index,
      });
      pendingDoc = [];
      index = captured.endIdx + 1;
      continue;
    }

    const memberStart = parseMemberStart(rawTrim);
    if (memberStart && !memberStart.restricted) {
      const isPublic =
        memberStart.access !== null ||
        (options.implicitPublic && memberStart.access === null);
      if (isPublic) {
        const kind = kindForKeyword(memberStart.keyword);
        const captured = captureDeclaration(lines, index);
        const name = memberNameFromSignature(kind, captured.signature);
        members.push({
          kind,
          name,
          signature: captured.signature,
          doc: pendingDoc.join('\n'),
          line: index + 1,
          order: index,
        });
        pendingDoc = [];
        if (captured.hasBody) {
          index = findBlockEnd(lines, index, captured.openIdx) + 1;
        } else {
          index = captured.endIdx + 1;
        }
        continue;
      }
      pendingDoc = [];
      index += 1;
      continue;
    }

    pendingDoc = [];
    index += 1;
    continue;
  }
  return { members, nested };
}

function parseSwiftFile(filePath, module) {
  const source = fs.readFileSync(filePath, 'utf8');
  const lines = scanLines(source);
  const types = [];
  const extensions = [];
  const topLevel = [];
  let pendingDoc = [];
  let index = 0;
  while (index < lines.length) {
    const line = lines[index];
    const rawTrim = line.raw.trim();

    if (rawTrim === '') {
      pendingDoc = [];
      index += 1;
      continue;
    }
    if (rawTrim.startsWith('///')) {
      if (line.depthBefore === 0) pendingDoc.push(docLineContent(rawTrim));
      index += 1;
      continue;
    }
    if (rawTrim.startsWith('//') || rawTrim.startsWith('import ') || rawTrim.startsWith('@_exported')) {
      index += 1;
      continue;
    }
    if (line.depthBefore !== 0) {
      pendingDoc = [];
      index += 1;
      continue;
    }
    if (ATTR_LINE_RE.test(rawTrim)) {
      index += 1;
      continue;
    }

    const typeMatch = rawTrim.match(TYPE_RE);
    if (typeMatch) {
      const kind = typeMatch[2];
      const name = typeMatch[3];
      const parsed = parseTypeAtWithAccess(lines, index, module, kind, name, pendingDoc.join('\n'), 0);
      parsed.type.file = path.relative(root, filePath);
      types.push(parsed.type);
      pendingDoc = [];
      index = parsed.endIdx + 1;
      continue;
    }

    const extMatch = rawTrim.match(EXT_RE);
    if (extMatch) {
      const isPublic = Boolean(extMatch[1]);
      const target = extMatch[2];
      const captured = captureDeclaration(lines, index, true);
      const openIdx = captured.openIdx;
      if (openIdx !== null) {
        const closeIdx = findBlockEnd(lines, index, openIdx);
        const bodyDepth = lines[openIdx].depthBefore + 1;
        const parsed = parseTypeBodyWithAccess(lines, openIdx + 1, closeIdx, bodyDepth, {
          parentKind: null,
          implicitPublic: isPublic,
          isProtocol: false,
        });
        extensions.push({
          target,
          members: parsed.members,
          nested: parsed.nested,
          isPublic,
          file: path.relative(root, filePath),
        });
        index = closeIdx + 1;
      } else {
        index = captured.endIdx + 1;
      }
      pendingDoc = [];
      continue;
    }

    const topMatch = rawTrim.match(TOPLEVEL_DECL_RE);
    if (topMatch) {
      const kind = topMatch[1];
      const captured = captureDeclaration(lines, index);
      const nameMatch = captured.signature.match(
        new RegExp(`\\b${kind}\\s+(\`?[^\\s(<:=\`]+)`),
      );
      const name = nameMatch ? nameMatch[1].replace(/`/g, '') : kind;
      topLevel.push({
        kind,
        name,
        signature: captured.signature,
        doc: pendingDoc.join('\n'),
        line: index + 1,
        order: index,
        module,
      });
      pendingDoc = [];
      if (captured.hasBody) {
        index = findBlockEnd(lines, index, captured.openIdx) + 1;
      } else {
        index = captured.endIdx + 1;
      }
      continue;
    }

    pendingDoc = [];
    index += 1;
  }
  return { types, extensions, topLevel };
}

function listSwiftFiles(dir) {
  const results = [];
  const walk = (current) => {
    const entries = fs.readdirSync(current, { withFileTypes: true });
    entries.sort((a, b) => (a.name < b.name ? -1 : a.name > b.name ? 1 : 0));
    for (const entry of entries) {
      const full = path.join(current, entry.name);
      if (entry.isDirectory()) {
        if (entry.name === 'Shaders') walk(full);
        else walk(full);
      } else if (entry.name.endsWith('.swift')) {
        results.push(full);
      }
    }
  };
  walk(dir);
  return results;
}

function collectModules() {
  const moduleDirs = fs
    .readdirSync(sourcesDir, { withFileTypes: true })
    .filter((entry) => entry.isDirectory())
    .map((entry) => entry.name);
  const ordered = [
    ...moduleOrder.filter((name) => moduleDirs.includes(name)),
    ...moduleDirs.filter((name) => !moduleOrder.includes(name)).sort(),
  ];
  const modules = new Map();
  for (const module of ordered) {
    const modulePath = path.join(sourcesDir, module);
    const files = listSwiftFiles(modulePath);
    const types = [];
    const extensions = [];
    const topLevel = [];
    for (const file of files) {
      const parsed = parseSwiftFile(file, module);
      types.push(...parsed.types);
      extensions.push(...parsed.extensions);
      topLevel.push(...parsed.topLevel);
    }
    const typeMap = new Map(types.map((type) => [type.name, type]));
    for (const ext of extensions) {
      const target = typeMap.get(ext.target);
      if (!target) continue;
      target.members.push(...ext.members);
      target.nested.push(...ext.nested);
    }
    types.sort((a, b) => (a.name < b.name ? -1 : a.name > b.name ? 1 : 0));
    topLevel.sort((a, b) => (a.name < b.name ? -1 : a.name > b.name ? 1 : a.name === b.name ? a.order - b.order : 0));
    if (types.length > 0 || topLevel.length > 0) {
      modules.set(module, { name: module, types, topLevel });
    }
  }
  return modules;
}

// ---------------------------------------------------------------------------
// Markdown rendering

function escapeProseSegment(segment) {
  return segment
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/\{/g, '&#123;')
    .replace(/\}/g, '&#125;');
}

function escapeOutsideInlineCode(line) {
  const parts = line.split(/(`+[^`]*`+)/g);
  return parts
    .map((part) => (part.startsWith('`') && part.endsWith('`') ? part : escapeProseSegment(part)))
    .join('');
}

function sanitizeMarkdown(markdown) {
  if (!markdown) return '';
  const lines = markdown.split('\n');
  const out = [];
  let inFence = false;
  for (const line of lines) {
    const trimmed = line.trim();
    if (!inFence && /^```/.test(trimmed)) {
      inFence = true;
      out.push(line);
      continue;
    }
    if (inFence) {
      if (/^```/.test(trimmed)) inFence = false;
      out.push(line);
      continue;
    }
    let processed = line.replace(/<doc:([^>]+)>/g, (_, identifier) => {
      const tail = identifier.split('/').filter(Boolean).pop() ?? identifier;
      return `\`${tail}\``;
    });
    processed = processed.replace(/``([^`\n]+)``/g, (_, symbol) => `\`${symbol}\``);
    out.push(escapeOutsideInlineCode(processed));
  }
  return out.join('\n').replace(/\s+$/, '');
}

function summarize(markdown, fallback) {
  if (!markdown) return fallback;
  let inFence = false;
  for (const rawLine of markdown.split('\n')) {
    const line = rawLine.trim();
    if (/^```/.test(line)) {
      inFence = !inFence;
      continue;
    }
    if (inFence || !line) continue;
    if (line.startsWith('- ') || line.startsWith('|') || line.startsWith('#')) continue;
    const cleaned = line
      .replace(/`([^`]*)`/g, '$1')
      .replace(/\s+/g, ' ')
      .trim();
    if (!cleaned) continue;
    return cleaned.length > 150 ? `${cleaned.slice(0, 147)}...` : cleaned;
  }
  return fallback;
}

function declarationBlock(signature) {
  return '```swift title="Declaration"\n' + signature + '\n```';
}

function frontmatter(title, description) {
  return [
    '---',
    `title: ${JSON.stringify(title)}`,
    `sidebar_label: ${JSON.stringify(title)}`,
    `description: ${JSON.stringify(description)}`,
    '---',
    '',
  ].join('\n');
}

function titleForMember(member, counts) {
  const base = !/^[A-Za-z_]/.test(member.name) && member.kind === 'method'
    ? `operator ${member.name}`
    : member.name;
  const count = counts.get(base) ?? 0;
  counts.set(base, count + 1);
  return count === 0 ? base : `${base} (${count + 1})`;
}

const GROUPS = [
  ['Enumeration Cases', 'case'],
  ['Initializers', 'initializer'],
  ['Properties', 'property'],
  ['Methods', 'method'],
  ['Subscripts', 'subscript'],
  ['Type Aliases', 'typealias'],
];

function renderTypeGroups(type, level) {
  const blocks = [];
  const heading = (lvl, text) => `${'#'.repeat(Math.max(2, Math.min(lvl, 6)))} ${text}`;

  if (type.nested && type.nested.length > 0) {
    blocks.push(heading(level, 'Nested Types'));
    for (const nested of type.nested) {
      blocks.push(heading(level + 1, nested.name));
      blocks.push(declarationBlock(nested.signature));
      const nestedDoc = sanitizeMarkdown(nested.doc);
      if (nestedDoc) blocks.push(nestedDoc);
      blocks.push(renderTypeGroups(nested, level + 2));
    }
  }

  for (const [label, kind] of GROUPS) {
    const items = type.members.filter((member) => member.kind === kind);
    if (items.length === 0) continue;
    blocks.push(heading(level, label));
    const counts = new Map();
    for (const member of items) {
      const memberTitle = titleForMember(member, counts);
      blocks.push(heading(level + 1, memberTitle));
      blocks.push(declarationBlock(member.signature));
      const doc = sanitizeMarkdown(member.doc);
      if (doc) blocks.push(doc);
    }
  }
  return blocks.join('\n\n');
}

function renderTypePage(type) {
  const description = summarize(type.doc, `Public ${type.kind} ${type.name} in ${type.module}.`);
  const parts = [
    frontmatter(type.name, description).trimEnd(),
    '',
    declarationBlock(type.signature),
  ];
  const doc = sanitizeMarkdown(type.doc);
  if (doc) parts.push(doc);
  const groups = renderTypeGroups(type, 2);
  if (groups) parts.push(groups);
  parts.push('');
  parts.push(`Defined in \`${type.file ?? type.module}\` and module \`${type.module}\`.`);
  parts.push('');
  return parts.join('\n\n').replace(/\n{3,}/g, '\n\n');
}

function renderModuleIndex(module) {
  const description = `Public API reference for the ${module.name} module.`;
  const lines = [
    frontmatter(module.name, description).trimEnd(),
    '',
    `Public API reference for \`${module.name}\`. ${moduleDescriptions[module.name] ?? ''}`.trim(),
    '',
    '## Types',
    '',
  ];
  for (const type of module.types) {
    const summary = summarize(type.doc, `${type.kind} ${type.name}`);
    const cleanSummary = escapeOutsideInlineCode(summary.replace(/[`]/g, ''));
    lines.push(`- [\`${type.name}\`](${type.name}.md) — ${cleanSummary}`);
  }
  if (module.topLevel.length > 0) {
    lines.push('', '## Top-level Declarations', '');
    for (const decl of module.topLevel) {
      const summary = summarize(decl.doc, '');
      const suffix = summary ? ` — ${escapeOutsideInlineCode(summary.replace(/[`]/g, ''))}` : '';
      lines.push(`- \`${decl.name}\` (${decl.kind})${suffix}`);
    }
  }
  lines.push('');
  return lines.join('\n');
}

function renderApiIndex(modules) {
  const lines = [
    frontmatter('API Reference', 'Generated reference for every public type, alias, and member across the ThreeSwift modules.').trimEnd(),
    '',
    'The API reference is generated from public Swift declarations and their documentation comments across `Sources/`. Pages are grouped by SwiftPM target; each type page lists the declaration, documentation, paired examples, and public members.',
    '',
    'Regenerate with `npm --prefix docs run docs:api` and verify with `npm --prefix docs run docs:api:check`. Never edit files under `docs/docs/api/` by hand.',
    '',
    '## Modules',
    '',
    '| Module | Public types | Scope |',
    '|---|---|---|',
  ];
  for (const module of modules.values()) {
    const description = moduleDescriptions[module.name] ?? `Public API of ${module.name}.`;
    lines.push(`| [\`${module.name}\`](${module.name}/index.md) | ${module.types.length} | ${description} |`);
  }
  const totalTypes = [...modules.values()].reduce((sum, module) => sum + module.types.length, 0);
  lines.push('', `${totalTypes} public types across ${modules.size} modules.`, '');
  return lines.join('\n');
}

function renderSidebar(modules) {
  return [...modules.values()].map((module) => ({
    type: 'category',
    label: module.name,
    link: { type: 'doc', id: `api/${module.name}/index` },
    items: module.types.map((type) => ({
      type: 'doc',
      id: `api/${module.name}/${type.name}`,
      label: type.name,
    })),
  }));
}

// ---------------------------------------------------------------------------
// Output and verification

function buildOutputs() {
  const modules = collectModules();
  const files = new Map();
  files.set('index.md', renderApiIndex(modules));
  for (const module of modules.values()) {
    files.set(`${module.name}/index.md`, renderModuleIndex(module));
    for (const type of module.types) {
      files.set(`${module.name}/${type.name}.md`, renderTypePage(type));
    }
  }
  const sidebar = renderSidebar(modules);
  return { modules, files, sidebar };
}

function listFiles(dir, prefix = '') {
  if (!fs.existsSync(dir)) return [];
  const results = [];
  for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
    const rel = prefix ? `${prefix}/${entry.name}` : entry.name;
    const full = path.join(dir, entry.name);
    if (entry.isDirectory()) results.push(...listFiles(full, rel));
    else results.push(rel);
  }
  return results.sort();
}

function countStats(modules) {
  let types = 0;
  let members = 0;
  for (const module of modules.values()) {
    for (const type of module.types) {
      types += 1;
      const stack = [type];
      while (stack.length) {
        const current = stack.pop();
        members += current.members.length;
        stack.push(...current.nested);
      }
    }
  }
  return { types, members, modules: modules.size };
}

const { modules, files, sidebar } = buildOutputs();
const stats = countStats(modules);
const sidebarContent = JSON.stringify(sidebar, null, 2) + '\n';

if (checkMode) {
  const existing = listFiles(apiDir);
  const expected = [...files.keys()].sort();
  const problems = [];
  for (const rel of expected) {
    const full = path.join(apiDir, rel);
    if (!fs.existsSync(full)) problems.push(`missing: docs/docs/api/${rel}`);
    else if (fs.readFileSync(full, 'utf8') !== files.get(rel)) problems.push(`out of date: docs/docs/api/${rel}`);
  }
  for (const rel of existing) {
    if (!files.has(rel)) problems.push(`stale: docs/docs/api/${rel}`);
  }
  if (!fs.existsSync(sidebarFile)) problems.push('missing: docs/api-sidebar.json');
  else if (fs.readFileSync(sidebarFile, 'utf8') !== sidebarContent) problems.push('out of date: docs/api-sidebar.json');
  if (problems.length > 0) {
    for (const problem of problems) console.error(problem);
    console.error(`API reference check failed: ${problems.length} problem(s). Run npm --prefix docs run docs:api.`);
    process.exit(1);
  }
  console.log(
    `API reference check passed: ${stats.types} types, ${stats.members} members, ${stats.modules} modules`,
  );
} else {
  fs.rmSync(apiDir, { recursive: true, force: true });
  fs.mkdirSync(apiDir, { recursive: true });
  for (const [rel, content] of files) {
    const full = path.join(apiDir, rel);
    fs.mkdirSync(path.dirname(full), { recursive: true });
    fs.writeFileSync(full, content, 'utf8');
  }
  fs.writeFileSync(sidebarFile, sidebarContent, 'utf8');
  console.log(
    `API reference generated: ${stats.types} types, ${stats.members} members, ${stats.modules} modules, ${files.size} pages`,
  );
}
