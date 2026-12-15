import {themes as prismThemes} from 'prism-react-renderer';
import type {Config} from '@docusaurus/types';
import type * as Preset from '@docusaurus/preset-classic';

const siteUrl = 'https://xquezme.github.io';
const baseUrl = '/three-swift/';

const structuredData = {
  '@context': 'https://schema.org',
  '@graph': [
    {
      '@type': 'WebSite',
      '@id': `${siteUrl}${baseUrl}#website`,
      url: `${siteUrl}${baseUrl}`,
      name: 'ThreeSwift',
      description:
        'A Swift package for Apple platforms that migrated the Three.js API, with paired Three.swift, Three.js, and Three.ts examples.',
      inLanguage: 'en',
    },
    {
      '@type': 'SoftwareSourceCode',
      name: 'ThreeSwift',
      description:
        'A Swift package for Apple platforms, migrated from Three.js, whose only rendering engine is Metal.',
      url: `${siteUrl}${baseUrl}`,
      codeRepository: 'https://github.com/xquezme/three-swift',
      programmingLanguage: 'Swift',
      runtimePlatform: 'iOS, macOS, tvOS, visionOS',
      applicationCategory: 'DeveloperApplication',
      keywords:
        'ThreeSwift, Three.js, Swift, Metal, 3D graphics, scene graph, iOS, macOS, tvOS, visionOS, SwiftUI, Objective-C, glTF, shaders, PBR',
      license: 'https://opensource.org/licenses/MIT',
      author: {'@id': `${siteUrl}${baseUrl}#organization`},
      publisher: {'@id': `${siteUrl}${baseUrl}#organization`},
    },
    {
      '@type': 'Organization',
      '@id': `${siteUrl}${baseUrl}#organization`,
      name: 'ThreeSwift contributors',
      url: 'https://github.com/xquezme/three-swift',
      logo: `${siteUrl}${baseUrl}img/logo.svg`,
    },
    {
      '@type': 'FAQPage',
      '@id': `${siteUrl}${baseUrl}#faq`,
      mainEntity: [
        {
          '@type': 'Question',
          name: 'What is ThreeSwift?',
          acceptedAnswer: {
            '@type': 'Answer',
            text: 'ThreeSwift is a Swift package for Apple platforms. It migrated the Three.js scene graph and class API to Swift, adds Swift concurrency and value-type math, and renders with Metal.',
          },
        },
        {
          '@type': 'Question',
          name: 'Is ThreeSwift a WebGL or WebGPU wrapper?',
          acceptedAnswer: {
            '@type': 'Answer',
            text: 'No. ThreeSwift renders with Metal only. WebGLRenderer and WebGPURenderer are migration typealiases only. It has no browser layer.',
          },
        },
        {
          '@type': 'Question',
          name: 'Which Apple platforms does ThreeSwift support?',
          acceptedAnswer: {
            '@type': 'Answer',
            text: 'iOS 18+ and macOS 15+ are supported targets. tvOS 18+ and visionOS 2+ also build. iOS and macOS use the same Swift sources and Metal renderer.',
          },
        },
        {
          '@type': 'Question',
          name: 'Can I migrate existing Three.js code?',
          acceptedAnswer: {
            '@type': 'Answer',
            text: 'Yes. ThreeSwift keeps Three.js class names, defaults, mutability, and behavior. Some Three.js features are still planned; check the API mapping reference for the current status.',
          },
        },
        {
          '@type': 'Question',
          name: 'Does ThreeSwift support SwiftUI and Objective-C?',
          acceptedAnswer: {
            '@type': 'Answer',
            text: 'Yes. MetalView hosts a live scene in SwiftUI. ThreeObjC provides Objective-C facades for math, scene objects, materials, loaders, renderers, and other public types.',
          },
        },
        {
          '@type': 'Question',
          name: 'Is ThreeSwift affiliated with Three.js?',
          acceptedAnswer: {
            '@type': 'Answer',
            text: 'No. ThreeSwift is a separate project that migrated the Three.js API.',
          },
        },
      ],
    },
  ],
};

const config: Config = {
  title: 'ThreeSwift',
  tagline: 'A Swift package migrated from Three.js',
  favicon: 'img/favicon.svg',

  url: siteUrl,
  baseUrl,
  organizationName: 'xquezme',
  projectName: 'three-swift',
  trailingSlash: false,

  onBrokenLinks: 'throw',
  onBrokenAnchors: 'throw',
  onDuplicateRoutes: 'throw',

  i18n: {
    defaultLocale: 'en',
    locales: ['en'],
  },

  headTags: [
    {
      tagName: 'script',
      attributes: {type: 'application/ld+json'},
      innerHTML: JSON.stringify(structuredData),
    },
  ],

  themes: [
    [
      '@easyops-cn/docusaurus-search-local',
      {
        hashed: true,
        docsDir: 'docs',
        docsRouteBasePath: '/docs',
        indexPages: true,
        indexBlog: false,
        language: ['en'],
      },
    ],
  ],

  stylesheets: [`${baseUrl}css/paired-tabs.css`],
  scripts: [{src: `${baseUrl}js/paired-tabs.js`, defer: true}],

  presets: [
    [
      'classic',
      {
        docs: {
          sidebarPath: './sidebars.ts',
          editUrl: 'https://github.com/xquezme/three-swift/tree/main/docs/',
          routeBasePath: 'docs',
          breadcrumbs: true,
          showLastUpdateTime: false,
          lastVersion: '0.1.0',
          versions: {
            current: {
              label: 'Next',
              path: 'next',
            },
          },
        },
        blog: false,
        theme: {
          customCss: './src/css/custom.css',
        },
        sitemap: {
          changefreq: 'weekly',
          priority: 0.5,
          filename: 'sitemap.xml',
        },
      } satisfies Preset.Options,
    ],
  ],

  themeConfig: {
    image: 'img/logo.svg',
    metadata: [
      {
        name: 'description',
        content:
          'ThreeSwift is a Swift package for Apple platforms that migrated the Three.js API and renders with Metal. Supports iOS 18+, macOS 15+, Swift concurrency, SwiftUI, and Objective-C.',
      },
      {
        name: 'keywords',
        content:
          'ThreeSwift, Three.js, Swift, Metal, 3D graphics, Apple platforms, iOS, macOS, tvOS, visionOS, Swift Package Manager, SwiftUI, Objective-C, glTF, PBR, shaders, scene graph',
      },
      {name: 'author', content: 'ThreeSwift contributors'},
      {name: 'twitter:card', content: 'summary_large_image'},
      {property: 'og:title', content: 'ThreeSwift'},
      {
        property: 'og:description',
        content:
          'A Swift package for Apple platforms that migrated the Three.js API and renders with Metal.',
      },
      {property: 'og:type', content: 'website'},
      {property: 'og:url', content: `${siteUrl}${baseUrl}`},
    ],
    colorMode: {
      defaultMode: 'light',
      respectPrefersColorScheme: true,
      disableSwitch: false,
    },
    navbar: {
      title: 'ThreeSwift',
      logo: {
        alt: 'ThreeSwift',
        src: 'img/logo.svg',
        srcDark: 'img/logo.svg',
      },
      items: [
        {to: '/docs', label: 'Docs', position: 'left'},
        {
          type: 'dropdown',
          label: 'Guides',
          position: 'left',
          items: [
            {to: '/docs/guides/getting-started', label: 'Getting Started'},
            {to: '/docs/guides/migration-guide', label: 'Migration Guide'},
            {to: '/docs/guides/architecture', label: 'Architecture'},
          ],
        },
        {to: '/docs/addons', label: 'Add-ons', position: 'left'},
        {to: '/docs/modules', label: 'Modules', position: 'left'},
        {to: '/docs/api', label: 'API', position: 'left'},
        {
          type: 'docsVersionDropdown',
          position: 'right',
          dropdownActiveClassDisabled: true,
        },
        {
          href: 'https://github.com/xquezme/three-swift',
          label: 'GitHub',
          position: 'right',
        },
      ],
    },
    footer: {
      style: 'light',
      links: [
        {
          title: 'Docs',
          items: [
            {label: 'Overview', to: '/docs'},
            {label: 'Getting Started', to: '/docs/guides/getting-started'},
            {label: 'Migration Guide', to: '/docs/guides/migration-guide'},
            {label: 'Architecture', to: '/docs/guides/architecture'},
            {label: 'Add-ons', to: '/docs/addons'},
            {label: 'SwiftUI', to: '/docs/addons/swiftui'},
          ],
        },
        {
          title: 'Reference',
          items: [
            {label: 'Modules', to: '/docs/modules'},
            {label: 'API Reference', to: '/docs/api'},
            {label: 'Changelog', href: 'https://github.com/xquezme/three-swift/blob/main/CHANGELOG.md'},
          ],
        },
        {
          title: 'Project',
          items: [
            {label: 'GitHub', href: 'https://github.com/xquezme/three-swift'},
            {label: 'Three.js', href: 'https://threejs.org'},
            {label: 'Issues', href: 'https://github.com/xquezme/three-swift/issues'},
          ],
        },
      ],
      copyright: `Copyright © ${new Date().getFullYear()} ThreeSwift contributors.`,
    },
    prism: {
      additionalLanguages: ['swift', 'glsl', 'bash', 'json'],
      theme: prismThemes.github,
      darkTheme: prismThemes.dracula,
    },
    docs: {
      sidebar: {
        hideable: true,
        autoCollapseCategories: true,
      },
    },
  } satisfies Config['themeConfig'],
};

export default config;