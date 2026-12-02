import Component from '@glimmer/component';
import { action } from '@ember/object';
import onInsert from 'dharanish-portfolio/modifiers/on-insert';

export interface AsciiSceneSignature {
  Element: HTMLDivElement;
  Args: {
    /** 'hero' = soaring 3D bird on dark bg; 'spec' = revolving 3D Earth on cream bg */
    variant?: 'hero' | 'spec';
  };
}

// Ordered from lightest whitespace/grain to densest ink for high tonal fidelity
const ASCII_RAMP =
  ' .\'`^",:;Il!i~+_-?][}{1)(|/tfjrxnuvczXYUJCLQ0OZmwqpdbkhao*#MW&8%B@$';

export default class AsciiScene extends Component<AsciiSceneSignature> {
  private rafId = 0;
  private isVisible = true;
  private intersectionObserver?: IntersectionObserver;
  private resizeObserver?: ResizeObserver;
  private cleanupFn?: () => void;

  get variant(): 'hero' | 'spec' {
    return this.args.variant ?? 'hero';
  }

  @action
  setup(container: HTMLElement) {
    const canvas = container.querySelector('canvas');
    if (!canvas) return;

    const ctx = canvas.getContext('2d');
    if (!ctx) return;

    const prefersReducedMotion =
      typeof window !== 'undefined' &&
      window.matchMedia('(prefers-reduced-motion: reduce)').matches;

    let mouseX = 0;
    let mouseY = 0;
    let targetMouseX = 0;
    let targetMouseY = 0;

    const onPointerMove = (e: PointerEvent) => {
      if (typeof window === 'undefined') return;
      targetMouseX = (e.clientX / window.innerWidth - 0.5) * 2;
      targetMouseY = (e.clientY / window.innerHeight - 0.5) * 2;
    };

    window.addEventListener('pointermove', onPointerMove, { passive: true });

    this.intersectionObserver = new IntersectionObserver(
      (entries) => {
        for (const entry of entries) {
          this.isVisible = entry.isIntersecting;
        }
      },
      { threshold: 0.01 },
    );
    this.intersectionObserver.observe(container);

    let viewW = 300;
    let viewH = 200;
    let cols = 60;
    let rows = 24;
    let cellW = 5;
    let cellH = 8;

    const updateSize = () => {
      const rect = container.getBoundingClientRect();
      viewW = Math.max(120, Math.floor(rect.width));
      viewH = Math.max(120, Math.floor(rect.height));
      const dpr = Math.min(window.devicePixelRatio || 1, 2);

      canvas.width = viewW * dpr;
      canvas.height = viewH * dpr;
      ctx.setTransform(dpr, 0, 0, dpr, 0, 0);

      // High-density monospace grid calibrated so spherical/organic forms retain fine detail
      cellW = this.variant === 'hero' ? 5.4 : 4.2;
      cellH = this.variant === 'hero' ? 9.2 : 7.0;
      cols = Math.max(28, Math.floor(viewW / cellW));
      rows = Math.max(18, Math.floor(viewH / cellH));
    };

    updateSize();
    this.resizeObserver = new ResizeObserver(updateSize);
    this.resizeObserver.observe(container);

    let disposeThree: (() => void) | undefined;

    const init = async () => {
      let useWebGL = false;
      let threeScene: {
        renderFrame: (
          time: number,
          mx: number,
          my: number,
        ) => { pixels: Uint8Array; w: number; h: number };
        dispose: () => void;
      } | null = null;

      try {
        const THREE = await import('three');
        if (this.isDestroyed) return;

        const renderer = new THREE.WebGLRenderer({
          alpha: false,
          antialias: true,
          powerPreference: 'low-power',
        });
        renderer.setClearColor(0x000000, 1);

        const scene = new THREE.Scene();
        const camera = new THREE.PerspectiveCamera(36, viewW / viewH, 0.1, 100);

        const group = new THREE.Group();
        scene.add(group);

        const disposables: Array<{ dispose: () => void }> = [];
        let updateModel: (time: number, mx: number, my: number) => void;

        if (this.variant === 'spec') {
          // -----------------------------------------------------------------
          // REALISTIC REVOLVING EARTH (continents, ocean specular glint,
          // drifting atmospheric clouds, polar caps & limb twilight)
          // -----------------------------------------------------------------
          camera.position.set(0, 0.12, 4.35);
          camera.lookAt(0, 0, 0);

          const texW = 512;
          const texH = 256;

          const albedoCanvas = document.createElement('canvas');
          albedoCanvas.width = texW;
          albedoCanvas.height = texH;
          const aCtx = albedoCanvas.getContext('2d');

          const specCanvas = document.createElement('canvas');
          specCanvas.width = texW;
          specCanvas.height = texH;
          const sCtx = specCanvas.getContext('2d');

          const bumpCanvas = document.createElement('canvas');
          bumpCanvas.width = texW;
          bumpCanvas.height = texH;
          const bCtx = bumpCanvas.getContext('2d');

          // Deterministic pseudo-noise helper for coastline detail & cloud wisps
          const hash = (x: number, y: number) => {
            const n = Math.sin(x * 127.1 + y * 311.7) * 43758.5453123;
            return n - Math.floor(n);
          };

          const drawDetailedPolygon = (
            targetCtx: CanvasRenderingContext2D,
            pts: Array<[number, number]>,
            jitter = 3.2,
          ) => {
            targetCtx.beginPath();
            for (let i = 0; i < pts.length; i++) {
              const p0 = pts[i]!;
              const p1 = pts[(i + 1) % pts.length]!;
              const steps = 6;
              for (let s = 0; s < steps; s++) {
                const t = s / steps;
                const bx = p0[0] + (p1[0] - p0[0]) * t;
                const by = p0[1] + (p1[1] - p0[1]) * t;
                const jx = (hash(bx * 0.2, by * 0.2) - 0.5) * jitter;
                const jy = (hash(by * 0.3, bx * 0.1) - 0.5) * jitter;
                const px = (bx / 256) * texW + jx;
                const py = (by / 128) * texH + jy;
                if (i === 0 && s === 0) targetCtx.moveTo(px, py);
                else targetCtx.lineTo(px, py);
              }
            }
            targetCtx.closePath();
            targetCtx.fill();
          };

          // World continents in 256x128 reference coords scaled cleanly to 512x256
          const continents: Array<Array<[number, number]>> = [
            // North America + Alaska + Central America
            [
              [14, 24],
              [34, 18],
              [62, 16],
              [78, 22],
              [72, 34],
              [66, 44],
              [56, 52],
              [52, 62],
              [44, 58],
              [42, 48],
              [34, 42],
              [28, 30],
            ],
            // Greenland
            [
              [82, 8],
              [104, 7],
              [107, 18],
              [96, 26],
              [84, 22],
            ],
            // South America
            [
              [56, 62],
              [68, 60],
              [86, 68],
              [92, 78],
              [84, 92],
              [76, 108],
              [69, 106],
              [65, 86],
              [60, 72],
            ],
            // UK & Ireland
            [
              [114, 24],
              [120, 22],
              [121, 30],
              [115, 31],
            ],
            // Continental Europe & Scandinavia
            [
              [122, 14],
              [142, 12],
              [152, 20],
              [150, 34],
              [138, 40],
              [124, 38],
              [118, 32],
              [124, 22],
            ],
            // Africa & Arabian Peninsula
            [
              [118, 42],
              [144, 43],
              [156, 44],
              [166, 52],
              [158, 60],
              [162, 68],
              [148, 84],
              [142, 96],
              [132, 92],
              [128, 72],
              [116, 62],
              [112, 50],
            ],
            // Madagascar
            [
              [160, 78],
              [164, 76],
              [163, 89],
              [158, 88],
            ],
            // Asia, India & SE Asia
            [
              [150, 14],
              [188, 12],
              [224, 16],
              [236, 26],
              [222, 36],
              [216, 46],
              [204, 54],
              [194, 62],
              [186, 52],
              [176, 60],
              [168, 48],
              [154, 42],
              [148, 28],
            ],
            // Japan
            [
              [226, 30],
              [233, 28],
              [230, 42],
              [224, 40],
            ],
            // Indonesia / Maritime Continent
            [
              [194, 65],
              [212, 66],
              [216, 73],
              [198, 72],
            ],
            // Australia
            [
              [196, 76],
              [214, 74],
              [226, 80],
              [224, 94],
              [208, 96],
              [194, 90],
            ],
            // New Zealand
            [
              [234, 94],
              [240, 92],
              [238, 102],
              [232, 100],
            ],
          ];

          if (aCtx && sCtx && bCtx) {
            // Albedo: deep dark oceans so continents stand out dramatically in ASCII
            aCtx.fillStyle = '#0c0c0c';
            aCtx.fillRect(0, 0, texW, texH);

            // Specular map: subtle water glint (#444444), matte continents (#101010)
            sCtx.fillStyle = '#444444';
            sCtx.fillRect(0, 0, texW, texH);

            // Bump map: flat oceans (#101010), elevated continents
            bCtx.fillStyle = '#101010';
            bCtx.fillRect(0, 0, texW, texH);

            for (const poly of continents) {
              aCtx.fillStyle = '#ffffff';
              drawDetailedPolygon(aCtx, poly, 5.0);

              sCtx.fillStyle = '#0e0e0e';
              drawDetailedPolygon(sCtx, poly, 5.0);

              bCtx.fillStyle = '#d8d8d8';
              drawDetailedPolygon(bCtx, poly, 5.0);
            }

            // Mountain range ridges inside major continents for bump relief
            bCtx.fillStyle = '#ffffff';
            for (let i = 0; i < 180; i++) {
              const poly = continents[i % continents.length]!;
              const pt = poly[i % poly.length]!;
              const cx = (pt[0] / 256) * texW + (hash(i, 9.1) - 0.5) * 16;
              const cy = (pt[1] / 128) * texH + (hash(i, 5.4) - 0.5) * 12;
              bCtx.beginPath();
              bCtx.arc(cx, cy, 2.5 + hash(i, 7.2) * 3, 0, Math.PI * 2);
              bCtx.fill();
            }

            // Polar ice caps (Arctic + Antarctica)
            aCtx.fillStyle = '#e0e0e0';
            aCtx.fillRect(0, 0, texW, 10);
            aCtx.fillRect(0, texH - 14, texW, 14);
            sCtx.fillStyle = '#202020';
            sCtx.fillRect(0, 0, texW, 10);
            sCtx.fillRect(0, texH - 14, texW, 14);
          }

          // Sparse high-altitude cloud wisps (kept subtle so continents stay sharp)
          const cloudCanvas = document.createElement('canvas');
          cloudCanvas.width = texW;
          cloudCanvas.height = texH;
          const cCtx = cloudCanvas.getContext('2d');
          if (cCtx) {
            cCtx.clearRect(0, 0, texW, texH);
            for (let i = 0; i < 65; i++) {
              const x = hash(i, 11.7) * texW;
              const y = 22 + hash(i, 19.3) * (texH - 44);
              const rx = 10 + hash(i, 23.1) * 24;
              const ry = 2 + hash(i, 31.9) * 4.5;
              cCtx.save();
              cCtx.translate(x, y);
              cCtx.rotate((hash(i, 37.2) - 0.5) * 0.35);
              cCtx.fillStyle = `rgba(255, 255, 255, ${0.14 + hash(i, 41.5) * 0.2})`;
              cCtx.beginPath();
              cCtx.ellipse(0, 0, rx, ry, 0, 0, Math.PI * 2);
              cCtx.fill();
              cCtx.restore();
            }
          }

          const earthTex = new THREE.CanvasTexture(albedoCanvas);
          const specTex = new THREE.CanvasTexture(specCanvas);
          const bumpTex = new THREE.CanvasTexture(bumpCanvas);
          const cloudTex = new THREE.CanvasTexture(cloudCanvas);
          disposables.push(earthTex, specTex, bumpTex, cloudTex);

          const earthGeo = new THREE.SphereGeometry(1.42, 48, 32);
          const earthMat = new THREE.MeshPhongMaterial({
            map: earthTex,
            specularMap: specTex,
            bumpMap: bumpTex,
            bumpScale: 0.055,
            specular: new THREE.Color(0x555555),
            shininess: 14,
          });
          disposables.push(earthGeo, earthMat);
          const earthMesh = new THREE.Mesh(earthGeo, earthMat);

          const cloudGeo = new THREE.SphereGeometry(1.445, 40, 28);
          const cloudMat = new THREE.MeshLambertMaterial({
            map: cloudTex,
            transparent: true,
            opacity: 0.25,
            depthWrite: false,
          });
          disposables.push(cloudGeo, cloudMat);
          const cloudMesh = new THREE.Mesh(cloudGeo, cloudMat);

          // Thin atmospheric limb halo (Fresnel effect via BackSide glow ring)
          const atmoGeo = new THREE.SphereGeometry(1.48, 40, 28);
          const atmoMat = new THREE.MeshBasicMaterial({
            color: 0x606060,
            transparent: true,
            opacity: 0.09,
            side: THREE.BackSide,
          });
          disposables.push(atmoGeo, atmoMat);
          const atmoMesh = new THREE.Mesh(atmoGeo, atmoMat);

          // Real 23.4° axial tilt
          group.rotation.z = 0.409;
          group.add(earthMesh, cloudMesh, atmoMesh);

          // Strong solar directional light creating a realistic day/night terminator
          const sunLight = new THREE.DirectionalLight(0xffffff, 2.3);
          sunLight.position.set(4.5, 2.0, 4.5);
          scene.add(sunLight);

          // Subtle earthshine / ambient so oceans and night limb stay softly visible
          const ambient = new THREE.AmbientLight(0x505050, 0.55);
          scene.add(ambient);

          updateModel = (time: number, mx: number, my: number) => {
            // Start facing Europe/Africa/Americas so continents are visible immediately
            earthMesh.rotation.y = -1.65 + time * 0.48 + mx * 0.85;
            cloudMesh.rotation.y = -1.65 + time * 0.58 + mx * 0.9;
            group.rotation.x = 0.16 + my * 0.25;
          };
        } else {
          // -----------------------------------------------------------------
          // REALISTIC ROAMING SOARING BIRD (Global Portfolio Overlay)
          // Smooth lathe fuselage, curved cambered airfoil wings with
          // fingered primary feathers, and natural 3D flight across the site
          // -----------------------------------------------------------------
          camera.position.set(0, 0.9, 8.8);
          camera.lookAt(0, 0, 0);

          const bodyMat = new THREE.MeshStandardMaterial({
            color: 0xffffff,
            roughness: 0.42,
            metalness: 0.12,
            side: THREE.DoubleSide,
          });
          disposables.push(bodyMat);

          // 1. Sleek tapered avian body via LatheGeometry (beak tip -> tail base)
          const lathePoints: Array<InstanceType<typeof THREE.Vector2>> = [];
          const profile: Array<[number, number]> = [
            [0.0, 1.62], // beak tip
            [0.045, 1.46], // beak mid
            [0.125, 1.24], // beak base
            [0.21, 1.08], // head crown
            [0.215, 0.92], // head back
            [0.185, 0.72], // neck
            [0.29, 0.46], // upper chest
            [0.34, 0.16], // breast
            [0.3, -0.2], // belly
            [0.21, -0.56], // lower torso
            [0.12, -0.84], // tail root
            [0.02, -0.96], // base tip
          ];
          for (const [r, y] of profile) {
            lathePoints.push(new THREE.Vector2(r, y));
          }
          const bodyGeo = new THREE.LatheGeometry(lathePoints, 20);
          bodyGeo.rotateX(Math.PI / 2);
          bodyGeo.scale(0.84, 0.76, 1.0);
          disposables.push(bodyGeo);
          const bodyMesh = new THREE.Mesh(bodyGeo, bodyMat);
          group.add(bodyMesh);

          // 2. Sculpted feathered tail fan (7 radiating overlapping tail feathers)
          const tailPivot = new THREE.Group();
          tailPivot.position.set(0, 0.02, -0.8);
          group.add(tailPivot);

          const featherShape = new THREE.Shape();
          featherShape.moveTo(-0.075, 0);
          featherShape.lineTo(-0.125, -0.92);
          featherShape.quadraticCurveTo(0, -1.14, 0.125, -0.92);
          featherShape.lineTo(0.075, 0);
          featherShape.closePath();

          const featherGeo = new THREE.ExtrudeGeometry(featherShape, {
            depth: 0.022,
            bevelEnabled: true,
            bevelThickness: 0.008,
            bevelSize: 0.008,
            bevelSegments: 1,
          });
          featherGeo.rotateX(Math.PI / 2);
          disposables.push(featherGeo);

          for (let f = -3; f <= 3; f++) {
            const fanMesh = new THREE.Mesh(featherGeo, bodyMat);
            fanMesh.rotation.y = f * 0.16;
            fanMesh.position.y = Math.abs(f) * -0.008;
            fanMesh.scale.setScalar(1 - Math.abs(f) * 0.045);
            tailPivot.add(fanMesh);
          }

          // 3. Parametric Cambered Airfoil Wing Mesh with deeply scalloped primary tips
          const createWingGeometry = (side: 1 | -1) => {
            const spanSegs = 28;
            const chordSegs = 8;
            const spanLen = 3.2;

            const positions: number[] = [];
            const uvs: number[] = [];
            const indices: number[] = [];

            for (let i = 0; i <= spanSegs; i++) {
              const s = i / spanSegs; // 0 = shoulder, 1 = wingtip
              const x = side * s * spanLen;

              // Swept leading edge & tapered chord with natural wrist bend at s=0.42
              const sweep =
                s < 0.42
                  ? s * 0.42
                  : 0.42 * 0.42 -
                    (s - 0.42) * 1.55 -
                    Math.pow(s - 0.42, 2) * 0.42;
              const chord =
                s < 0.45
                  ? 0.96 - s * 0.16
                  : Math.max(0.14, 0.89 - (s - 0.45) * 1.25);

              // Deep splayed primary wingtip feathers (s > 0.72)
              const notch =
                s > 0.72
                  ? Math.max(0, Math.sin((s - 0.72) * Math.PI * 14)) * 0.16
                  : 0;

              // Natural gull/eagle span camber arch
              const spanArch = Math.sin(s * Math.PI * 0.85) * 0.2;

              for (let j = 0; j <= chordSegs; j++) {
                const c = j / chordSegs; // 0 = leading edge, 1 = trailing edge
                const z = 0.28 + sweep - c * (chord + notch * c);
                const camber = Math.sin(c * Math.PI) * 0.072 * (1 - s * 0.55);
                const y = spanArch + camber;

                positions.push(x, y, z);
                uvs.push(s, c);
              }
            }

            const stride = chordSegs + 1;
            for (let i = 0; i < spanSegs; i++) {
              for (let j = 0; j < chordSegs; j++) {
                const a = i * stride + j;
                const b = (i + 1) * stride + j;
                const c = (i + 1) * stride + (j + 1);
                const d = i * stride + (j + 1);
                if (side === 1) {
                  indices.push(a, b, d, b, c, d);
                } else {
                  indices.push(a, d, b, b, d, c);
                }
              }
            }

            const geo = new THREE.BufferGeometry();
            geo.setAttribute(
              'position',
              new THREE.Float32BufferAttribute(positions, 3),
            );
            geo.setAttribute('uv', new THREE.Float32BufferAttribute(uvs, 2));
            geo.setIndex(indices);
            geo.computeVertexNormals();
            return { geo, basePositions: new Float32Array(positions) };
          };

          const rightWingData = createWingGeometry(1);
          const leftWingData = createWingGeometry(-1);
          disposables.push(rightWingData.geo, leftWingData.geo);

          const rightWingMesh = new THREE.Mesh(rightWingData.geo, bodyMat);
          rightWingMesh.position.set(0.18, 0.06, 0.2);
          const leftWingMesh = new THREE.Mesh(leftWingData.geo, bodyMat);
          leftWingMesh.position.set(-0.18, 0.06, 0.2);
          group.add(rightWingMesh, leftWingMesh);

          // Smoothstep helper for organic flap-to-glide transitions
          const smoothstep = (edge0: number, edge1: number, x: number) => {
            const t = Math.max(0, Math.min(1, (x - edge0) / (edge1 - edge0)));
            return t * t * (3 - 2 * t);
          };

          const computeFlightState = (time: number) => {
            // 8.4s cycle: ~4.2s calm wingbeats followed by ~4.2s serene thermal glide
            const cycleLen = 8.4;
            const cTime = time % cycleLen;
            const flapIn = smoothstep(0.0, 0.85, cTime);
            const flapOut = 1 - smoothstep(3.5, 4.5, cTime);
            const flapAmp = flapIn * flapOut;

            // Asymmetric stroke phase: smooth power downstroke, fluid recovery upstroke
            const omega = 3.6;
            const rawPhase = time * omega;
            const asymPhase = rawPhase + 0.22 * Math.sin(rawPhase);

            return { flapAmp, asymPhase, omega };
          };

          const deformWing = (
            wingData: {
              geo: InstanceType<typeof THREE.BufferGeometry>;
              basePositions: Float32Array;
            },
            time: number,
            side: 1 | -1,
          ) => {
            const posAttr = wingData.geo.getAttribute(
              'position',
            ) as InstanceType<typeof THREE.BufferAttribute>;
            const arr = posAttr.array as Float32Array;
            const base = wingData.basePositions;

            const { flapAmp, asymPhase } = computeFlightState(time);
            const spanSegs = 28;
            const chordSegs = 8;
            const stride = chordSegs + 1;

            // Subtle micro-flutter at wingtips while gliding in wind
            const glideBreeze =
              (1 - flapAmp) * Math.sin(time * 2.1 + side * 0.4);

            for (let i = 0; i <= spanSegs; i++) {
              const s = i / spanSegs; // 0 = shoulder, 1 = wingtip
              // Traveling aeroelastic wave from shoulder -> wrist -> primary tip
              const localPhase = asymPhase - s * 1.45;
              const stroke = Math.sin(localPhase);

              // Dihedral resting glide angle (+0.16 rad slight upward V-curve)
              const glideDihedral =
                0.16 * s + glideBreeze * Math.pow(s, 1.8) * 0.06;
              // Active wing angle sweeps between +0.52 rad (up) and -0.46 rad (down)
              const activeAngle = flapAmp * stroke * 0.48 * Math.pow(s, 0.75);
              const totalAngle = glideDihedral + activeAngle;

              // Wrist tuck on upstroke (recovery): outer half folds inward slightly when stroke > 0
              const upstrokeFactor = Math.max(0, stroke) * flapAmp;
              const wristFold =
                s > 0.35
                  ? 1 - upstrokeFactor * 0.16 * Math.pow((s - 0.35) / 0.65, 1.1)
                  : 1;

              // Forward/aft sweep during stroke (wings sweep slightly forward on downstroke, back on upstroke)
              const sweepOffset = -flapAmp * stroke * 0.24 * Math.pow(s, 1.2);

              // Pitch/feathering twist so trailing edge trails upward on downstroke
              const twist =
                flapAmp * Math.cos(localPhase) * s * 0.19 -
                upstrokeFactor * 0.1 * s;

              for (let j = 0; j <= chordSegs; j++) {
                const idx = (i * stride + j) * 3;
                const c = j / chordSegs;
                const bx = base[idx]!;
                const by = base[idx + 1]!;
                const bz = base[idx + 2]!;

                // Preserve bone/wing arc length rather than vertically stretching
                const cosA = Math.cos(totalAngle);
                const sinA = Math.sin(totalAngle);
                const spanDist = Math.abs(bx) * wristFold;

                arr[idx] = side * spanDist * cosA;
                arr[idx + 1] = by + spanDist * sinA + (c - 0.3) * twist;
                arr[idx + 2] = bz + sweepOffset;
              }
            }
            posAttr.needsUpdate = true;
            wingData.geo.computeVertexNormals();
          };

          const keyLight = new THREE.DirectionalLight(0xffffff, 2.5);
          keyLight.position.set(4, 6.5, 4.5);
          scene.add(keyLight);

          const rimLight = new THREE.DirectionalLight(0xdddddd, 1.35);
          rimLight.position.set(-5, -2, 3);
          scene.add(rimLight);

          const ambient = new THREE.AmbientLight(0x505050, 0.85);
          scene.add(ambient);

          // Parametric roaming flight path across the full viewport
          const getFlightPos = (t: number, mx: number, my: number) => {
            const halfH = 2.45;
            const maxX = Math.max(1.15, halfH * camera.aspect * 0.78);
            const x =
              Math.cos(t * 0.18 - 0.5) * maxX * 0.78 +
              Math.sin(t * 0.1) * maxX * 0.22 +
              mx * 0.42;
            const y =
              Math.sin(t * 0.26 + 0.35) * 1.35 +
              Math.cos(t * 0.14) * 0.35 -
              my * 0.32;
            const z = Math.sin(t * 0.18 - 0.5) * 0.65 - 0.25;
            return { x, y, z };
          };

          let smoothYaw = -0.6;
          let smoothPitch = 0.18;
          let smoothBank = 0;

          updateModel = (time: number, mx: number, my: number) => {
            deformWing(rightWingData, time, 1);
            deformWing(leftWingData, time, -1);

            const { flapAmp, asymPhase } = computeFlightState(time);
            // Body rises slightly as wings push air downward (-sin(asymPhase))
            const downstrokeLift = -Math.sin(asymPhase - 0.5) * flapAmp;

            // Tail pitches and spreads slightly to counter stroke torque & stabilize glide
            tailPivot.rotation.x =
              0.06 + downstrokeLift * 0.08 + Math.sin(time * 0.65) * 0.03;
            tailPivot.scale.x = 1 + (1 - flapAmp) * 0.14;

            // Compute position & tangent velocity so bird naturally faces & banks into turns
            const dt = 0.08;
            const pNow = getFlightPos(time, mx, my);
            const pPrev = getFlightPos(time - dt, mx, my);
            const pNext = getFlightPos(time + dt, mx, my);

            const vx = (pNext.x - pPrev.x) / (2 * dt);
            const vy = (pNext.y - pPrev.y) / (2 * dt);
            const vz = (pNext.z - pPrev.z) / (2 * dt);

            const targetYaw = Math.atan2(vx, vz);
            const vxPrev = (pNow.x - pPrev.x) / dt;
            const vzPrev = (pNow.z - pPrev.z) / dt;
            const vxNext = (pNext.x - pNow.x) / dt;
            const vzNext = (pNext.z - pNow.z) / dt;
            let yawRate =
              (Math.atan2(vxNext, vzNext) - Math.atan2(vxPrev, vzPrev)) / dt;
            if (yawRate > Math.PI) yawRate -= Math.PI * 2;
            if (yawRate < -Math.PI) yawRate += Math.PI * 2;

            const targetPitch =
              -Math.atan2(vy, Math.hypot(vx, vz)) * 0.38 +
              0.2 -
              downstrokeLift * 0.05;
            const targetBank = Math.max(-0.44, Math.min(0.44, -yawRate * 1.2));

            // Shortest-angle exponential smoothing so turns & cursor motion never twitch
            let yawDiff = targetYaw - smoothYaw;
            if (yawDiff > Math.PI) yawDiff -= Math.PI * 2;
            if (yawDiff < -Math.PI) yawDiff += Math.PI * 2;
            smoothYaw += yawDiff * 0.14;
            smoothPitch += (targetPitch - smoothPitch) * 0.14;
            smoothBank += (targetBank - smoothBank) * 0.12;

            group.scale.setScalar(0.76);
            group.position.set(pNow.x, pNow.y + downstrokeLift * 0.1, pNow.z);
            group.rotation.order = 'YXZ';
            group.rotation.y = smoothYaw;
            group.rotation.x = smoothPitch;
            group.rotation.z = smoothBank;
          };
        }

        const gl = renderer.getContext();
        let pixelBuffer = new Uint8Array(cols * rows * 4);
        let lastCols = cols;
        let lastRows = rows;
        renderer.setSize(cols, rows, false);

        useWebGL = true;
        threeScene = {
          renderFrame: (time: number, mx: number, my: number) => {
            // Sync WebGL render buffer & camera aspect exactly with ASCII grid
            if (cols !== lastCols || rows !== lastRows) {
              lastCols = cols;
              lastRows = rows;
              renderer.setSize(cols, rows, false);
              pixelBuffer = new Uint8Array(cols * rows * 4);
            }
            const aspect = viewW / viewH;
            if (Math.abs(camera.aspect - aspect) > 0.01) {
              camera.aspect = aspect;
              camera.updateProjectionMatrix();
            }

            updateModel(time, mx, my);

            renderer.render(scene, camera);
            gl.readPixels(
              0,
              0,
              lastCols,
              lastRows,
              gl.RGBA,
              gl.UNSIGNED_BYTE,
              pixelBuffer,
            );
            return { pixels: pixelBuffer, w: lastCols, h: lastRows };
          },
          dispose: () => {
            for (const item of disposables) {
              item.dispose();
            }
            renderer.dispose();
          },
        };
        disposeThree = threeScene.dispose;
      } catch {
        useWebGL = false;
      }

      let lastFilterKey = '';
      let lastDrawNow = performance.now();

      const drawAscii = (timeSec: number, nowMs = performance.now()) => {
        if (viewW <= 0 || viewH <= 0) return;

        const dtSec = Math.min(
          0.05,
          Math.max(0.001, (nowMs - lastDrawNow) / 1000),
        );
        lastDrawNow = nowMs;

        ctx.clearRect(0, 0, viewW, viewH);

        const fontSize = this.variant === 'hero' ? 8.6 : 6.4;
        ctx.font = `600 ${fontSize}px "JetBrains Mono", ui-monospace, monospace`;
        ctx.textBaseline = 'top';

        // Frame-rate-independent exponential smoothing for silky cursor parallax
        const mouseEase = 1 - Math.exp(-5.5 * dtSec);
        mouseX += (targetMouseX - mouseX) * mouseEase;
        mouseY += (targetMouseY - mouseY) * mouseEase;

        // Detect main Hero section (#top) viewport boundary so bird is white + glowing
        // on the dark green Hero and switches to header bordo (#710508) on all other sections/pages
        const heroEl =
          this.variant === 'hero' && typeof document !== 'undefined'
            ? document.getElementById('top')
            : null;
        const heroBottom = heroEl
          ? heroEl.getBoundingClientRect().bottom
          : -9999;

        if (this.variant === 'hero') {
          let heroLumSum = 0;
          let otherLumSum = 0;
          let activeStyle = '';

          if (useWebGL && threeScene) {
            const {
              pixels,
              w: sampleW,
              h: sampleH,
            } = threeScene.renderFrame(timeSec, mouseX, mouseY);

            for (let r = 0; r < rows; r++) {
              const py = r * cellH;
              const inHero =
                heroBottom <= 0
                  ? 0
                  : py <= heroBottom - 64
                    ? 1
                    : py >= heroBottom
                      ? 0
                      : (heroBottom - py) / 64;

              // Quantize inHero blend to ~16 steps so adjacent glyphs share fillStyle without GC churn
              const qHero = Math.round(inHero * 16) / 16;

              const sy = sampleH - 1 - Math.min(sampleH - 1, r);
              for (let c = 0; c < cols; c++) {
                const sx = Math.min(sampleW - 1, c);
                const idx = (sy * sampleW + sx) * 4;
                const pr = pixels[idx] ?? 0;
                if (pr < 12) continue;

                const pg = pixels[idx + 1] ?? 0;
                const pb = pixels[idx + 2] ?? 0;
                const lum = (0.299 * pr + 0.587 * pg + 0.114 * pb) / 255;

                if (lum < 0.045) continue;

                const charIndex = Math.min(
                  ASCII_RAMP.length - 1,
                  Math.floor(lum * ASCII_RAMP.length),
                );
                const ch = ASCII_RAMP[charIndex];
                if (!ch || ch === ' ') continue;

                heroLumSum += inHero * lum;
                otherLumSum += (1 - inHero) * lum;

                const qLum = Math.round(lum * 16) / 16;
                const hi = qLum > 0.52;
                const wR = hi ? 255 : 244;
                const wG = hi ? 255 : 238;
                const wB = hi ? 255 : 232;
                const wA = hi ? 0.78 + qLum * 0.22 : 0.34 + qLum * 0.38;

                const hR = hi ? 168 : 113;
                const hG = hi ? 18 : 5;
                const hB = hi ? 22 : 8;
                const hA = hi ? 0.64 + qLum * 0.25 : 0.38 + qLum * 0.32;

                const rr = Math.round(hR + (wR - hR) * qHero);
                const gg = Math.round(hG + (wG - hG) * qHero);
                const bb = Math.round(hB + (wB - hB) * qHero);
                const aa = (hA + (wA - hA) * qHero).toFixed(2);
                const style = `rgba(${rr},${gg},${bb},${aa})`;

                if (style !== activeStyle) {
                  activeStyle = style;
                  ctx.fillStyle = style;
                }
                ctx.fillText(ch, c * cellW, py);
              }
            }
          } else {
            const cx = cols * (0.5 + Math.cos(timeSec * 0.18 - 0.5) * 0.28);
            const cy = rows * (0.45 + Math.sin(timeSec * 0.26 + 0.35) * 0.22);
            for (let r = 0; r < rows; r++) {
              const py = r * cellH;
              const inHero = py < heroBottom ? 1 : 0;
              for (let c = 0; c < cols; c++) {
                const dx = (c - cx) / (cols * 0.16);
                const flapY =
                  Math.abs(dx) * 0.45 * Math.sin(timeSec * 1.9 - Math.abs(dx));
                const dy = (r - cy) / (rows * 0.18) + flapY;
                const wingShape =
                  Math.exp(-dy * dy * 8) * Math.exp(-Math.abs(dx) * 1.1);
                if (wingShape < 0.14) continue;
                const charIndex = Math.min(
                  ASCII_RAMP.length - 1,
                  Math.floor(wingShape * ASCII_RAMP.length),
                );
                const ch = ASCII_RAMP[charIndex];
                if (!ch || ch === ' ') continue;
                heroLumSum += inHero * wingShape;
                otherLumSum += (1 - inHero) * wingShape;
                ctx.fillStyle = inHero
                  ? `rgba(255, 255, 255, ${Math.min(0.95, wingShape * 0.95)})`
                  : `rgba(113, 5, 8, ${Math.min(0.8, wingShape * 0.85)})`;
                ctx.fillText(ch, c * cellW, py);
              }
            }
          }

          // Match outer optical glow to active surface with smooth CSS filter transition
          const heroRatio =
            heroLumSum + otherLumSum > 0
              ? heroLumSum / (heroLumSum + otherLumSum)
              : heroBottom > viewH * 0.5
                ? 1
                : 0;
          const filterKey = heroRatio >= 0.45 ? 'white' : 'bordo';
          if (filterKey !== lastFilterKey) {
            lastFilterKey = filterKey;
            canvas.style.filter =
              filterKey === 'white'
                ? 'drop-shadow(0 0 10px rgba(255,255,255,0.88)) drop-shadow(0 0 24px rgba(255,255,255,0.52)) drop-shadow(0 0 44px rgba(236,230,223,0.32))'
                : 'drop-shadow(0 0 9px rgba(113,5,8,0.54)) drop-shadow(0 0 22px rgba(113,5,8,0.28)) drop-shadow(0 0 38px rgba(113,5,8,0.14))';
          }
        } else if (useWebGL && threeScene) {
          const {
            pixels,
            w: sampleW,
            h: sampleH,
          } = threeScene.renderFrame(timeSec, mouseX, mouseY);

          for (let r = 0; r < rows; r++) {
            const sy = sampleH - 1 - Math.min(sampleH - 1, r);
            for (let c = 0; c < cols; c++) {
              const sx = Math.min(sampleW - 1, c);
              const idx = (sy * sampleW + sx) * 4;
              const lum =
                (0.299 * (pixels[idx] ?? 0) +
                  0.587 * (pixels[idx + 1] ?? 0) +
                  0.114 * (pixels[idx + 2] ?? 0)) /
                255;

              if (lum < 0.045) continue;

              const charIndex = Math.min(
                ASCII_RAMP.length - 1,
                Math.floor(lum * ASCII_RAMP.length),
              );
              const ch = ASCII_RAMP[charIndex];
              if (!ch || ch === ' ') continue;

              // Spec card: Earth continents in rich header bordo (#710508), oceans/night subtle slate
              ctx.fillStyle =
                lum > 0.34
                  ? `rgba(113, 5, 8, ${0.65 + lum * 0.35})`
                  : `rgba(20, 34, 32, ${0.24 + lum * 0.55})`;

              ctx.fillText(ch, c * cellW, r * cellH);
            }
          }
        } else {
          // Pure 2D mathematical Earth fallback if WebGL is unavailable
          const cx = cols * 0.5;
          const cy = rows * 0.48;
          for (let r = 0; r < rows; r++) {
            for (let c = 0; c < cols; c++) {
              const dx = ((c - cx) * cellW) / (Math.min(viewW, viewH) * 0.36);
              const dy = ((r - cy) * cellH) / (Math.min(viewW, viewH) * 0.36);
              const d2 = dx * dx + dy * dy;
              if (d2 > 1) continue;
              const z = Math.sqrt(1 - d2);
              const lon = Math.atan2(dx, z) + timeSec * 0.5;
              const lat = Math.asin(dy);
              const land =
                Math.sin(lon * 2.4 + Math.cos(lat * 3)) *
                Math.cos(lat * 2.1 - Math.sin(lon * 1.5));
              const shade = Math.max(
                0.12,
                (dx * 0.5 - dy * 0.3 + z * 0.7) * (land > 0.08 ? 1.0 : 0.38),
              );
              const charIndex = Math.min(
                ASCII_RAMP.length - 1,
                Math.floor(shade * ASCII_RAMP.length),
              );
              const ch = ASCII_RAMP[charIndex];
              if (!ch || ch === ' ') continue;
              ctx.fillStyle =
                land > 0.08
                  ? `rgba(113, 5, 8, ${Math.min(0.95, 0.45 + shade * 0.5)})`
                  : `rgba(20, 34, 32, ${0.2 + shade * 0.35})`;
              ctx.fillText(ch, c * cellW, r * cellH);
            }
          }
        }
      };

      drawAscii(0.85);

      if (prefersReducedMotion) return;

      // Full native display refresh rate (60Hz+) for Hero roaming bird,
      // 30fps for subtle Earth card to stay effortless on GPU/battery
      const minInterval = this.variant === 'hero' ? 0 : 32;
      let lastFrameTime = 0;
      const startTime = performance.now();

      const loop = (now: number) => {
        if (this.isDestroyed) return;
        this.rafId = requestAnimationFrame(loop);

        if (
          !this.isVisible ||
          document.hidden ||
          (minInterval > 0 && now - lastFrameTime < minInterval)
        ) {
          return;
        }
        lastFrameTime = now;

        drawAscii((now - startTime) / 1000, now);
      };

      this.rafId = requestAnimationFrame(loop);
    };

    void init();

    this.cleanupFn = () => {
      window.removeEventListener('pointermove', onPointerMove);
      if (disposeThree) disposeThree();
    };
  }

  willDestroy() {
    super.willDestroy();
    if (this.rafId) cancelAnimationFrame(this.rafId);
    this.intersectionObserver?.disconnect();
    this.resizeObserver?.disconnect();
    this.cleanupFn?.();
  }

  <template>
    <div
      aria-hidden="true"
      class="pointer-events-none select-none overflow-hidden"
      {{onInsert this.setup}}
      ...attributes
    >
      <canvas
        class="block h-full w-full transition-[filter] duration-500 ease-out"
      ></canvas>
    </div>
  </template>
}
