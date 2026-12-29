import UIKit
import SceneKit

@main
final class AppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?
    func application(_ application: UIApplication, didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.rootViewController = Game()
        self.window = window
        window.makeKeyAndVisible()
        return true
    }
}

final class Game: UIViewController {
    private let stage = SCNView(frame: .zero, options: nil)
    private let score = UILabel()
    private let hint = UILabel()
    private var cubes: [SCNNode] = []
    private let order = [4, 2, 6, 1, 8, 3, 0, 7, 5, 4]
    private var step = 0
    private let navy = UIColor(red: 0.025, green: 0.05, blue: 0.13, alpha: 1)
    private let blue = UIColor(red: 0.08, green: 0.48, blue: 1, alpha: 1)
    private let gold = UIColor(red: 1, green: 0.68, blue: 0.04, alpha: 1)

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = navy
        let scene = SCNScene()
        let camera = SCNNode()
        camera.camera = SCNCamera()
        camera.camera?.fieldOfView = 44
        camera.position = SCNVector3(0, 0, 6)
        scene.rootNode.addChildNode(camera)
        scene.background.contents = navy
        stage.backgroundColor = navy
        stage.scene = scene
        stage.pointOfView = camera
        stage.autoenablesDefaultLighting = true
        stage.preferredFramesPerSecond = 30
        view.addSubview(stage)
        for i in 0..<9 {
            let box = SCNBox(width: 0.78, height: 0.78, length: 0.78, chamferRadius: 0)
            box.materials = [SCNMaterial()]
            let cube = SCNNode(geometry: box)
            cube.position = SCNVector3(Float(i % 3 - 1) * 1.4, Float(1 - i / 3) * 1.4, i == 4 ? 0.48 : 0)
            cube.eulerAngles = SCNVector3(0.44, Float(i) * 0.37, 0.12)
            scene.rootNode.addChildNode(cube)
            cubes.append(cube)
            let spin = SCNAction.rotateBy(x: 0, y: 6.2831853, z: 0, duration: 4 + Double(i) * 0.33)
            cube.runAction(SCNAction.repeatForever(spin))
        }
        stage.isPlaying = true
        stage.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(tap(_:))))
        for label in [score, hint] {
            label.textAlignment = .center
            label.textColor = .white
            view.addSubview(label)
        }
        score.font = .boldSystemFont(ofSize: 30)
        hint.font = .systemFont(ofSize: 17)
        update()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        let w = view.bounds.width, h = view.bounds.height
        let side = min(w, max(1, h - 170))
        stage.frame = CGRect(x: (w-side)/2, y: (h-side)/2, width: side, height: side)
        score.frame = CGRect(x: 0, y: (h-side)/2 - 57, width: w, height: 44)
        hint.frame = CGRect(x: 0, y: (h+side)/2 + 14, width: w, height: 34)
    }

    private func update() {
        let done = step == order.count
        for (i, cube) in cubes.enumerated() {
            cube.geometry?.firstMaterial?.diffuse.contents = (done || i == order[step]) ? gold : blue
        }
        score.text = done ? "Cleared!" : "Prism Rush   \(step)/10"
        hint.text = done ? "Tap the scene to replay" : "Tap the gold cube"
    }

    @objc private func tap(_ gesture: UITapGestureRecognizer) {
        if step == order.count { step = 0; update(); return }
        let point = gesture.location(in: stage)
        guard let hit = stage.hitTest(point, options: nil).first else { return }
        if hit.node === cubes[order[step]] {
            step += 1
            update()
        } else {
            hint.text = "Blue cube. Find gold."
        }
    }
}
