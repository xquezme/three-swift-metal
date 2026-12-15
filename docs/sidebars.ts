import type {SidebarsConfig} from '@docusaurus/plugin-content-docs';
import apiSidebar from './api-sidebar.json';

const moduleDocs = [
  'ThreeMath',
  'ThreeCore',
  'ThreeTextures',
  'ThreeMaterials',
  'ThreeNodes',
  'ThreeCurves',
  'ThreeGeometries',
  'ThreeObjects',
  'ThreeAnimation',
  'ThreeAudio',
  'ThreeHelpers',
  'ThreeControls',
  'ThreeRenderMetal',
  'ThreePostprocessing',
  'ThreeLoaders',
  'ThreeExporters',
  'ThreeDSL',
];

const sidebars: SidebarsConfig = {
  docsSidebar: [
    {
      type: 'doc',
      id: 'index',
      label: 'Overview',
    },
    {
      type: 'category',
      label: 'Guides',
      link: {
        type: 'generated-index',
        title: 'Guides',
        description:
          'Install ThreeSwift, translate a Three.js scene, and learn how the package is put together.',
        slug: '/guides',
      },
      items: [
        {type: 'doc', id: 'guides/getting-started', label: 'Getting Started'},
        {type: 'doc', id: 'guides/migration-guide', label: 'Migration Guide'},
        {type: 'doc', id: 'guides/architecture', label: 'Architecture'},
        {type: 'doc', id: 'guides/compatibility', label: 'Compatibility and limitations'},
      ],
    },
    {
      type: 'category',
      label: 'Add-ons',
      link: {
        type: 'doc',
        id: 'addons/index',
      },
      items: [
        {type: 'doc', id: 'addons/loaders', label: 'Loaders'},
        {type: 'doc', id: 'addons/postprocessing', label: 'Post-processing'},
        {type: 'doc', id: 'addons/controls', label: 'Controls'},
        {type: 'doc', id: 'addons/swiftui', label: 'SwiftUI'},
        {type: 'doc', id: 'addons/objective-c', label: 'Objective-C'},
      ],
    },
    {
      type: 'category',
      label: 'Examples',
      link: {type: 'doc', id: 'examples/index'},
      items: [],
    },
    {
      type: 'category',
      label: 'Modules',
      link: {
        type: 'doc',
        id: 'modules/index',
      },
      items: moduleDocs.map((module) => ({
        type: 'doc' as const,
        id: `modules/${module}`,
        label: module,
      })),
    },
    {
      type: 'category',
      label: 'API Reference',
      link: {
        type: 'doc',
        id: 'api/index',
      },
      items: apiSidebar as SidebarsConfig[string],
    },
  ],
};

export default sidebars;
