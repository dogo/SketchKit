import Testing
import UIKit

@testable import SketchKit

@MainActor
struct SceneIsolationTests {
    @Test
    func keyboardFramesStayWithTheirWindowScene() async throws {
        let app = UIApplication.shared
        try #require(app.supportsMultipleScenes)
        let first = try await waitForScene(in: app)
        let existing = app.connectedScenes
        let request = UISceneSessionActivationRequest(role: .windowApplication)
        app.activateSceneSession(for: request) { error in
            Issue.record(error)
        }
        let second = try await waitForScene(in: app, excluding: existing)
        defer { app.requestSceneSessionDestruction(second.session, options: nil) }

        try #require(first !== second)
        try #require(first.session.persistentIdentifier != second.session.persistentIdentifier)

        let cache = SKKeyboard.shared
        let fallback = cache.lastKeyboardFrame(for: nil)
        let firstFrame = cache.lastKeyboardFrame(for: first)
        let secondFrame = cache.lastKeyboardFrame(for: second)
        defer {
            cache.setLastKeyboardFrame(firstFrame, for: first)
            cache.setLastKeyboardFrame(secondFrame, for: second)
            cache.setLastKeyboardFrame(fallback, for: nil)
        }
        cache.setLastKeyboardFrame(nil, for: first)
        cache.setLastKeyboardFrame(nil, for: second)
        let fallbackFrame = CGRect(x: 0, y: 320, width: 320, height: 320)
        cache.setLastKeyboardFrame(fallbackFrame, for: nil)

        let left = SceneWindow(scene: first)
        let right = SceneWindow(scene: second)
        try #require(left.view.window?.windowScene === first)
        try #require(right.view.window?.windowScene === second)

        left.showKeyboard(height: 216)
        #expect(cache.lastKeyboardFrame(for: second) == nil)
        #expect(right.cachedHeight() == 0)

        right.showKeyboard(height: 144)
        #expect(left.cachedHeight() == 216)
        #expect(right.cachedHeight() == 144)

        left.hideKeyboard()
        #expect(cache.lastKeyboardFrame(for: first) == nil)
        #expect(left.cachedHeight() == 0)
        #expect(right.cachedHeight() == 144)
        #expect(cache.lastKeyboardFrame(for: nil) == fallbackFrame)
    }

    private func waitForScene(
        in app: UIApplication,
        excluding existing: Set<UIScene> = []
    ) async throws -> UIWindowScene {
        let deadline = ContinuousClock.now + .seconds(10)
        while ContinuousClock.now < deadline {
            if let scene = app.connectedScenes.subtracting(existing).compactMap({ $0 as? UIWindowScene }).first {
                return scene
            }
            try await Task.sleep(for: .milliseconds(100))
        }
        throw SceneError.activationTimedOut
    }

    private enum SceneError: Error {
        case activationTimedOut
    }
}

@MainActor
private struct SceneWindow {
    let window: UIWindow
    let view = UIView(frame: CGRect(x: 0, y: 0, width: 320, height: 640))
    // Scope synthetic events to a single guide, even when both scenes share a screen.
    private let center = NotificationCenter()

    init(scene: UIWindowScene) {
        window = UIWindow(windowScene: scene)
        window.addSubview(view)
        let guide = KeyboardLayoutGuide(notificationCenter: center)
        view.addLayoutGuide(guide)
        guide.setUp()
    }

    func showKeyboard(height: CGFloat) {
        let frame = CGRect(x: 0, y: view.bounds.maxY - height, width: view.bounds.width, height: height)
        let screenFrame = window.convert(view.convert(frame, to: window), to: nil)
        center.post(
            name: UIResponder.keyboardWillChangeFrameNotification,
            object: window.windowScene?.screen,
            userInfo: [
                UIResponder.keyboardFrameEndUserInfoKey: NSValue(cgRect: screenFrame),
                UIResponder.keyboardAnimationDurationUserInfoKey: CGFloat.zero
            ]
        )
    }

    func hideKeyboard() {
        center.post(name: UIResponder.keyboardWillHideNotification, object: window.windowScene?.screen, userInfo: [
            UIResponder.keyboardAnimationDurationUserInfoKey: CGFloat.zero
        ])
    }

    // A new guide reads the scene cache instead of reusing an existing constraint.
    func cachedHeight() -> CGFloat? {
        let reader = UIView(frame: view.frame)
        window.addSubview(reader)
        defer { reader.removeFromSuperview() }
        return reader.keyboardLayout.heightConstraint?.constant
    }
}
