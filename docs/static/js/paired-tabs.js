(() => {
  if (window.__threeSwiftPairedTabsLoaded) return;
  window.__threeSwiftPairedTabsLoaded = true;

  const STORAGE_KEY = 'three-swift-doc-language';
  const JS_LANGUAGES = new Set(['js', 'javascript', 'mjs']);
  const TS_LANGUAGES = new Set(['ts', 'typescript']);
  const SWIFT_LANGUAGES = new Set(['swift']);
  const CODE_BLOCK_SELECTOR = '.theme-code-block';
  const TOOLBAR_SELECTOR = '[data-three-pair-toolbar]';
  const HIDDEN_CLASS = 'three-pair-hidden';
  const LANGUAGES = ['swift', 'js', 'typescript'];
  const LABELS = {
    js: 'Three.js',
    typescript: 'Three.ts',
    swift: 'Three.swift',
  };
  const groups = [];
  let currentLanguage = 'swift';

  try {
    const stored = window.localStorage.getItem(STORAGE_KEY);
    if (stored === 'js' || stored === 'typescript' || stored === 'swift') {
      currentLanguage = stored;
    }
  } catch {
    // Storage can be unavailable in private or embedded contexts.
  }

  function languageOf(block) {
    const pre = block.matches && block.matches('pre') ? block : block.querySelector('pre');
    if (!pre) return null;
    const candidates = [pre, pre.querySelector('code')];
    for (const element of candidates) {
      if (!element) continue;
      const value =
        typeof element.className === 'string'
          ? element.className
          : element.getAttribute('class') || '';
      const match = value.match(/language-([A-Za-z0-9_-]+)/);
      if (match) return match[1].toLowerCase();
    }
    return null;
  }

  function isCodeBlock(element) {
    return Boolean(element && element.matches && element.matches(CODE_BLOCK_SELECTOR));
  }

  function nextCodeBlock(element) {
    let sibling = element.nextElementSibling;
    while (sibling) {
      if (isCodeBlock(sibling)) return sibling;
      const tag = sibling.tagName;
      if (tag === 'SCRIPT' || tag === 'STYLE' || tag === 'LINK' || tag === 'TEMPLATE') {
        sibling = sibling.nextElementSibling;
        continue;
      }
      return null;
    }
    return null;
  }

  function isManaged(block) {
    return groups.some(
      (group) =>
        group.blocks.js === block ||
        group.blocks.typescript === block ||
        group.blocks.swift === block,
    );
  }

  function pruneGroups() {
    for (let index = groups.length - 1; index >= 0; index -= 1) {
      const group = groups[index];
      const connected =
        group.blocks.js.isConnected &&
        group.blocks.swift.isConnected &&
        (!group.blocks.typescript || group.blocks.typescript.isConnected);
      if (!connected) {
        group.toolbar.remove();
        groups.splice(index, 1);
      }
    }
  }

  function cleanupOrphanToolbars(root) {
    for (const toolbar of root.querySelectorAll(TOOLBAR_SELECTOR)) {
      if (!toolbar.isConnected) continue;
      if (!isCodeBlock(toolbar.nextElementSibling)) {
        toolbar.remove();
      }
    }
  }

  function removePrecedingToolbars(block) {
    let previous = block.previousElementSibling;
    while (previous && previous.matches && previous.matches(TOOLBAR_SELECTOR)) {
      const old = previous;
      previous = previous.previousElementSibling;
      old.remove();
    }
  }

  function applyLanguage(language) {
    currentLanguage = language;
    pruneGroups();
    for (const group of groups) {
      const target = group.blocks[language] && group.blocks[language].isConnected ? language : 'swift';
      for (const candidate of LANGUAGES) {
        const block = group.blocks[candidate];
        if (!block) continue;
        block.classList.toggle(HIDDEN_CLASS, candidate !== target);
      }
      for (const button of group.buttons) {
        const selected = button.dataset.threeLanguage === target;
        button.setAttribute('aria-selected', selected ? 'true' : 'false');
        button.classList.toggle('three-pair-button-selected', selected);
      }
    }
  }

  function selectLanguage(language, persist) {
    applyLanguage(language);
    if (persist) {
      try {
        window.localStorage.setItem(STORAGE_KEY, language);
      } catch {
        // Ignore storage failures.
      }
    }
  }

  function annotateTypeScript(source) {
    return source.replace(
      /^(\s*)(const|let)\s+([A-Za-z_$][A-Za-z0-9_$]*)\s*=\s*new\s+(THREE\.[A-Za-z0-9_$]+)\s*\(/gm,
      '$1$2 $3: $4 = new $4(',
    );
  }

  function createTypeScriptBlock(jsBlock) {
    const clone = jsBlock.cloneNode(true);
    clone.classList.remove(HIDDEN_CLASS);
    delete clone.dataset.threePair;
    delete clone.dataset.threeUnpaired;
    const pre = clone.querySelector('pre') || clone;
    const code = clone.querySelector('pre code') || clone.querySelector('code');
    if (code) {
      const lines = Array.from(code.querySelectorAll('.token-line'));
      const source = lines.length
        ? lines.map((line) => line.textContent || '').join('\n')
        : code.textContent || '';
      code.textContent = annotateTypeScript(source);
    }
    for (const element of [pre, code]) {
      if (!element || typeof element.className !== 'string') continue;
      element.className = element.className
        .replace(/language-(?:js|javascript|mjs)\b/g, 'language-typescript')
        .replace(/\s+/g, ' ')
        .trim();
      if (element.tagName === 'CODE' && !/language-/.test(element.className)) {
        element.className = (element.className + ' language-typescript').trim();
      }
    }
    return clone;
  }

  function buildGroup(jsBlock, typescriptBlock, swiftBlock) {
    removePrecedingToolbars(jsBlock);
    let tsBlock = typescriptBlock;
    if (!tsBlock) {
      tsBlock = createTypeScriptBlock(jsBlock);
      jsBlock.parentNode.insertBefore(tsBlock, jsBlock.nextSibling);
    }
    typescriptBlock = tsBlock;
    const toolbar = document.createElement('div');
    toolbar.className = 'three-pair-toolbar';
    toolbar.setAttribute('data-three-pair-toolbar', '');

    const switcher = document.createElement('div');
    switcher.className = 'three-pair-switch';
    switcher.setAttribute('role', 'tablist');
    switcher.setAttribute('aria-label', 'Example language');

    const blocks = {js: jsBlock, typescript: typescriptBlock || null, swift: swiftBlock};
    const buttons = [];
    for (const language of LANGUAGES) {
      if (!blocks[language]) continue;
      const button = document.createElement('button');
      button.type = 'button';
      button.className = 'three-pair-button';
      button.dataset.threeLanguage = language;
      button.setAttribute('role', 'tab');
      button.setAttribute('aria-selected', 'false');
      button.textContent = LABELS[language];
      button.addEventListener('click', () => selectLanguage(language, true));
      buttons.push(button);
      switcher.appendChild(button);
    }
    toolbar.appendChild(switcher);

    jsBlock.dataset.threePair = 'js';
    jsBlock.dataset.threeUnpaired = 'false';
    swiftBlock.dataset.threePair = 'swift';
    swiftBlock.dataset.threeUnpaired = 'false';
    if (typescriptBlock) {
      typescriptBlock.dataset.threePair = 'typescript';
      typescriptBlock.dataset.threeUnpaired = 'false';
    }

    jsBlock.parentNode.insertBefore(toolbar, jsBlock);
    groups.push({blocks, toolbar, buttons});
  }

  function enhance(root) {
    pruneGroups();
    cleanupOrphanToolbars(root);
    const blocks = Array.from(root.querySelectorAll(CODE_BLOCK_SELECTOR));
    for (const block of blocks) {
      if (block.dataset.threePair && !isManaged(block)) {
        delete block.dataset.threePair;
        delete block.dataset.threeUnpaired;
        block.classList.remove(HIDDEN_CLASS);
      }
    }

    let added = 0;
    for (let index = 0; index < blocks.length; index += 1) {
      const jsBlock = blocks[index];
      if (jsBlock.dataset.threePair) continue;
      if (!JS_LANGUAGES.has(languageOf(jsBlock))) continue;
      let swiftBlock = nextCodeBlock(jsBlock);
      if (!swiftBlock || swiftBlock.dataset.threePair) continue;
      let typescriptBlock = null;
      if (TS_LANGUAGES.has(languageOf(swiftBlock))) {
        const candidate = nextCodeBlock(swiftBlock);
        if (
          !candidate ||
          candidate.dataset.threePair ||
          !SWIFT_LANGUAGES.has(languageOf(candidate))
        ) {
          continue;
        }
        typescriptBlock = swiftBlock;
        swiftBlock = candidate;
      }
      if (!SWIFT_LANGUAGES.has(languageOf(swiftBlock)) || swiftBlock.dataset.threePair) continue;
      buildGroup(jsBlock, typescriptBlock, swiftBlock);
      added += 1;
    }
    if (added > 0 || groups.length > 0) applyLanguage(currentLanguage);
    return added;
  }

  let scheduled = false;
  function scheduleEnhance() {
    if (scheduled) return;
    scheduled = true;
    window.setTimeout(() => {
      scheduled = false;
      enhance(document);
    }, 0);
  }

  function observe() {
    if (typeof MutationObserver === 'undefined') return;
    const observer = new MutationObserver((mutations) => {
      for (const mutation of mutations) {
        if (
          mutation.type === 'childList' &&
          (mutation.addedNodes.length || mutation.removedNodes.length)
        ) {
          scheduleEnhance();
          return;
        }
      }
    });
    observer.observe(document.body, {childList: true, subtree: true});
  }

  function boot() {
    pruneGroups();
    enhance(document);
    observe();
  }

  window.addEventListener('storage', (event) => {
    if (event.key !== STORAGE_KEY) return;
    if (event.newValue === 'js' || event.newValue === 'typescript' || event.newValue === 'swift') {
      applyLanguage(event.newValue);
    }
  });

  function start() {
    window.setTimeout(boot, 0);
  }

  if (document.readyState === 'complete') {
    start();
  } else {
    window.addEventListener('load', start, {once: true});
  }
})();
