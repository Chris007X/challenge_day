import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { steps: Array }

  async connect() {
    try {
      const THREE = await import("three")
      const { OrbitControls } = await import("three/addons/controls/OrbitControls")
      this.THREE = THREE
      this.setupScene(THREE, OrbitControls)
    } catch (e) {
      console.warn('Three.js not available:', e)
      this.element.innerHTML = '<p class="text-center text-muted p-4">Vue 3D indisponible</p>'
    }
  }

  disconnect() {
    if (this.animationId) cancelAnimationFrame(this.animationId)
    if (this.renderer) {
      this.renderer.dispose()
      this.element.innerHTML = ''
    }
  }

  setupScene(THREE, OrbitControls) {
    const w = this.element.offsetWidth || 350
    const h = this.element.offsetHeight || 300

    // Scene
    const scene = new THREE.Scene()
    scene.background = new THREE.Color(0x1A1A2E)

    // Camera
    const camera = new THREE.PerspectiveCamera(60, w / h, 0.1, 1000)
    camera.position.set(0, 5, 20)

    // Renderer
    const renderer = new THREE.WebGLRenderer({ antialias: true })
    renderer.setSize(w, h)
    renderer.setPixelRatio(window.devicePixelRatio)
    this.element.appendChild(renderer.domElement)
    this.renderer = renderer

    // Controls
    const controls = new OrbitControls(camera, renderer.domElement)
    controls.enableDamping = true
    controls.dampingFactor = 0.05

    // Fibonacci spiral tube
    this.buildSpiralTube(scene, THREE)

    // Step nodes
    this.buildStepNodes(scene, THREE)

    // Ambient light
    scene.add(new THREE.AmbientLight(0xffffff, 0.6))
    const dirLight = new THREE.DirectionalLight(0x6C63FF, 0.8)
    dirLight.position.set(5, 10, 5)
    scene.add(dirLight)

    // Animation loop
    const animate = () => {
      this.animationId = requestAnimationFrame(animate)
      controls.update()
      scene.rotation.y += 0.002
      renderer.render(scene, camera)
    }
    animate()
  }

  buildSpiralTube(scene, THREE) {
    const PHI = 1.618033988749895
    const points = []
    let r = 0.5
    let angle = 0
    let z = 0

    for (let i = 0; i < 200; i++) {
      const t = i / 200
      angle = t * Math.PI * 10
      r = 0.5 * Math.pow(PHI, t * 4)
      z = t * 15 - 7.5

      if (r < 15) {
        points.push(new THREE.Vector3(
          r * Math.cos(angle),
          r * Math.sin(angle),
          z
        ))
      }
    }

    const curve = new THREE.CatmullRomCurve3(points)
    const tubeGeo = new THREE.TubeGeometry(curve, 100, 0.08, 8, false)
    const tubeMat = new THREE.MeshPhongMaterial({
      color: 0x6C63FF,
      transparent: true,
      opacity: 0.8,
      emissive: 0x2A20AA,
      emissiveIntensity: 0.3
    })
    scene.add(new THREE.Mesh(tubeGeo, tubeMat))
    this.spiralCurve = curve
  }

  buildStepNodes(scene, THREE) {
    const steps = this.stepsValue
    if (!steps || !steps.length || !this.spiralCurve) return

    steps.forEach((step, i) => {
      const t = (i + 1) / (steps.length + 1)
      const point = this.spiralCurve.getPointAt(Math.min(t, 0.95))

      const sphereGeo = new THREE.SphereGeometry(0.4, 16, 16)
      const color = step.status === 'completed' ? 0xD4A843 : 0x6C63FF
      const sphereMat = new THREE.MeshPhongMaterial({
        color,
        emissive: step.status === 'completed' ? 0x6B4A00 : 0x1A0A66,
        emissiveIntensity: 0.4
      })
      const sphere = new THREE.Mesh(sphereGeo, sphereMat)
      sphere.position.copy(point)
      scene.add(sphere)
    })
  }

  show2D() {
    this.element.style.display = 'none'
    document.getElementById('btn-2d')?.classList.add('active')
    document.getElementById('btn-3d')?.classList.remove('active')
  }

  show3D() {
    this.element.style.display = 'block'
    document.getElementById('btn-3d')?.classList.add('active')
    document.getElementById('btn-2d')?.classList.remove('active')
  }
}
