import type {ReactNode} from 'react';
import Layout from '@theme/Layout';
import Link from '@docusaurus/Link';
import CodeBlock from '@theme/CodeBlock';
import useBaseUrl from '@docusaurus/useBaseUrl';
import styles from './index.module.css';

const installSample = `dependencies: [
    .package(url: "https://github.com/xquezme/three-swift.git", from: "0.1.0")
]`;

const jsSample = `import * as THREE from 'three';

const scene = new THREE.Scene();
const camera = new THREE.PerspectiveCamera(75, 16 / 9, 0.1, 1000);
const geometry = new THREE.BoxGeometry(1, 1, 1);
const material = new THREE.MeshStandardMaterial({ color: 0x00ff00 });
const mesh = new THREE.Mesh(geometry, material);

scene.add(mesh);
camera.position.z = 5;`;

const tsSample = `import * as THREE from 'three';

const scene: THREE.Scene = new THREE.Scene();
const camera: THREE.PerspectiveCamera = new THREE.PerspectiveCamera(75, 16 / 9, 0.1, 1000);
const geometry: THREE.BoxGeometry = new THREE.BoxGeometry(1, 1, 1);
const material: THREE.MeshStandardMaterial = new THREE.MeshStandardMaterial({ color: 0x00ff00 });
const mesh: THREE.Mesh = new THREE.Mesh(geometry, material);

scene.add(mesh);
camera.position.z = 5;`;

const swiftSample = `import ThreeSwift

@MainActor
func makeScene(canvas: MetalCanvas) throws {
    let scene = Scene()
    let camera = PerspectiveCamera(75, 16.0 / 9.0, 0.1, 1000)
    let geometry = BoxGeometry(1, 1, 1)
    let material = MeshStandardMaterial(parameters: .init(color: 0x00ff00))
    let mesh = Mesh(geometry: geometry, material: material)

    scene.add(mesh)
    camera.position.z = 5

    let renderer = try MetalRenderer(canvas: canvas)
    renderer.render(scene, camera)
}`;

const capabilities = [
  {
    title: 'Three.js API',
    description: 'Keep Three.js class names, defaults, properties, and methods.',
  },
  {
    title: 'Metal rendering',
    description: 'Render with one Metal backend. There is no WebGL layer.',
  },
  {
    title: 'Swift concurrency',
    description: 'Use main-actor scene objects and Sendable value math.',
  },
  {
    title: 'Apple platforms',
    description: 'Build for iOS, macOS, tvOS, and visionOS.',
  },
  {
    title: 'SwiftUI',
    description: 'Host a live scene with MetalView. Configure callbacks for frames and display changes.',
  },
  {
    title: 'Objective-C',
    description: 'Use the ThreeObjC facade from Objective-C code and examples.',
  },
];

const addons = [
  {
    title: 'Loaders',
    description: 'Load glTF, FBX, OBJ, PLY, compressed textures, and more.',
    to: '/docs/addons/loaders',
  },
  {
    title: 'Post-processing',
    description: 'Run EffectComposer chains with bloom, output, and shader passes.',
    to: '/docs/addons/postprocessing',
  },
  {
    title: 'Controls',
    description: 'Move cameras and objects with orbit, transform, and drag controls.',
    to: '/docs/addons/controls',
  },
  {
    title: 'SwiftUI and Objective-C',
    description: 'Host Metal views in SwiftUI and wrap scenes for Objective-C.',
    to: '/docs/addons/swiftui',
  },
];

const faqs = [
  {
    question: 'What is ThreeSwift?',
    answer:
      'ThreeSwift is a Swift package for Apple platforms. It migrated the Three.js scene graph and class API to Swift, adds Swift concurrency and value-type math, and renders with Metal.',
  },
  {
    question: 'Is ThreeSwift a WebGL or WebGPU wrapper?',
    answer:
      'No. ThreeSwift renders with Metal only. WebGLRenderer and WebGPURenderer are migration typealiases only. It has no browser layer.',
  },
  {
    question: 'Which Apple platforms does ThreeSwift support?',
    answer:
      'iOS 18+ and macOS 15+ are supported targets. tvOS 18+ and visionOS 2+ also build. iOS and macOS use the same Swift sources and Metal renderer.',
  },
  {
    question: 'Can I migrate existing Three.js code?',
    answer:
      'Yes. ThreeSwift keeps Three.js class names, defaults, mutability, and behavior. Some Three.js features are still planned; check the API mapping reference for the current status.',
  },
  {
    question: 'Does ThreeSwift support SwiftUI and Objective-C?',
    answer:
      'Yes. MetalView hosts a live scene in SwiftUI. ThreeObjC provides Objective-C facades for math, scene objects, materials, loaders, renderers, and other public types.',
  },
  {
    question: 'Is ThreeSwift affiliated with Three.js?',
    answer: 'No. ThreeSwift is a separate project that migrated the Three.js API.',
  },
];

export default function Home(): ReactNode {
  const logoUrl = useBaseUrl('/img/logo.svg');
  const heroImageUrl = useBaseUrl('/img/hero.png');

  return (
    <Layout
      title="Independent Swift package migrated from Three.js"
      description="ThreeSwift is a Swift package for Apple platforms that migrated the Three.js API. Metal is the only renderer."
    >
      <header className={styles.hero}>
        <div className={styles.container}>
          <div className={styles.heroIntro}>
            <img className={styles.heroMark} src={logoUrl} alt="" width={48} height={48} />
            <h1 className={styles.title}>A Swift package for Apple platforms that migrated the Three.js API</h1>
            <p className={styles.subtitle}>
              ThreeSwift keeps the Three.js class API. It uses Swift value types, strict concurrency,
              and Metal for rendering.
            </p>
            <div className={styles.actions}>
              <Link className={`${styles.button} ${styles.primary}`} to="/docs/guides/getting-started">
                Get started
              </Link>
              <Link className={`${styles.button} ${styles.secondary}`} to="/docs/addons">
                Add-ons
              </Link>
              <Link className={`${styles.button} ${styles.ghost}`} to="/docs/api">
                API reference
              </Link>
            </div>
          </div>

          <div className={styles.startGrid}>
            <section className={styles.startCard}>
              <h2>Install ThreeSwift</h2>
              <CodeBlock language="swift" title="Package.swift">
                {installSample}
              </CodeBlock>
              <p>
                Or follow the <Link to="/docs/guides/getting-started">installation steps</Link> for
                Swift Package Manager and Xcode.
              </p>
            </section>
            <section className={styles.startCard}>
              <h2>Render a scene</h2>
              <img
                src={heroImageUrl}
                alt="ThreeSwift showcase rendered with Metal: a teal torus knot, coral sphere, gold icosahedron, and pearl on a pedestal"
                width={1600}
                height={1000}
              />
              <p>
                Read <Link to="/docs/guides/getting-started">Getting Started</Link> to build the
                first scene.
              </p>
            </section>
          </div>
        </div>
      </header>

      <main>
        <section className={styles.section}>
          <div className={styles.container}>
            <div className={styles.sectionHead}>
              <h2>Explore capabilities</h2>
              <p>
                Use the class API, Metal renderer, platform hosts, and add-on modules. Import one
                module or import the ThreeSwift umbrella.
              </p>
            </div>
            <div className={styles.cardGrid}>
              {capabilities.map((capability) => (
                <article className={styles.card} key={capability.title}>
                  <h3>{capability.title}</h3>
                  <p>{capability.description}</p>
                </article>
              ))}
            </div>
          </div>
        </section>

        <section className={`${styles.section} ${styles.surface}`}>
          <div className={styles.container}>
            <div className={styles.sectionHead}>
              <h2>Add-ons</h2>
              <p>
                Add-ons use the same class API and module layout as Three.swift. Import only the
                module that your scene uses.
              </p>
            </div>
            <div className={styles.cardGrid}>
              {addons.map((addon) => (
                <Link className={styles.linkCard} key={addon.title} to={addon.to}>
                  <h3>{addon.title}</h3>
                  <p>{addon.description}</p>
                </Link>
              ))}
            </div>
            <p className={styles.moreLink}>
              <Link to="/docs/addons">View all add-ons</Link>
              {' · '}
              <Link to="/docs/modules">View modules</Link>
            </p>
          </div>
        </section>

        <section className={`${styles.section} ${styles.surface}`}>
          <div className={styles.container}>
            <div className={styles.sectionHead}>
              <h2>Compare Three.js and Three.swift</h2>
              <p>
                Switch between Three.swift, Three.js, and Three.ts. Three.swift is the default
                tab.
              </p>
            </div>
            <div className={styles.codeCard}>
              <CodeBlock language="js">{jsSample}</CodeBlock>
              <CodeBlock language="typescript">{tsSample}</CodeBlock>
              <CodeBlock language="swift">{swiftSample}</CodeBlock>
            </div>
          </div>
        </section>

        <section className={styles.section}>
          <div className={styles.container}>
            <div className={styles.sectionHead}>
              <h2>Frequently asked questions</h2>
              <p>Short answers about what ThreeSwift is and where it fits.</p>
            </div>
            <div className={styles.cardGrid}>
              {faqs.map((faq) => (
                <article className={styles.card} key={faq.question}>
                  <h3>{faq.question}</h3>
                  <p>{faq.answer}</p>
                </article>
              ))}
            </div>
          </div>
        </section>
      </main>
    </Layout>
  );
}