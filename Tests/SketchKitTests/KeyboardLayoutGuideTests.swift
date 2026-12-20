#if os(iOS)
import Testing
import UIKit

@testable import SketchKit

@MainActor
struct KeyboardLayoutGuideTests {
    private let center = NotificationCenter()
    private let view = LayoutTrackingView(frame: CGRect(x: 0, y: 0, width: 320, height: 640))
    private let guide: KeyboardLayoutGuide
    private let keyboardFrame = CGRect(x: 0, y: 424, width: 320, height: 216)

    init() {
        guide = KeyboardLayoutGuide(notificationCenter: center)
        view.addLayoutGuide(guide)
    }

    // Stay synchronous on the main actor while the shared scene cache is in use.
    private func withEmptyCache(for scene: AnyObject? = nil, _ body: () throws -> Void) rethrows {
        let cache = SKKeyboard.shared
        let previous = cache.lastKeyboardFrame(for: scene)
        cache.setLastKeyboardFrame(nil, for: scene)
        defer { cache.setLastKeyboardFrame(previous, for: scene) }
        try body()
    }

    private func postFrame(_ frame: CGRect, screen: UIScreen? = nil, userInfo: [AnyHashable: Any] = [:]) {
        var info: [AnyHashable: Any] = [
            UIResponder.keyboardFrameEndUserInfoKey: NSValue(cgRect: frame),
            UIResponder.keyboardAnimationDurationUserInfoKey: CGFloat(0.25)
        ]
        info.merge(userInfo) { _, value in value }
        center.post(name: UIResponder.keyboardWillChangeFrameNotification, object: screen, userInfo: info)
    }

    @Test
    func setupPinsGuideToViewWithZeroInitialHeight() throws {
        try withEmptyCache {
            guide.setUp()

            let height = try #require(guide.heightConstraint)
            #expect(height.constant == 0)
            let constraints = view.constraints
            #expect(constraints.contains {
                $0.firstAnchor == guide.leftAnchor && $0.secondAnchor == view.leftAnchor
            })
            #expect(constraints.contains {
                $0.firstAnchor == guide.rightAnchor && $0.secondAnchor == view.rightAnchor
            })
            let bottom = try #require(constraints.first { $0.firstAnchor == guide.bottomAnchor })
            #expect(bottom.isActive)
            #expect(bottom.secondAnchor == view.safeBottomAnchor)
        }
    }

    @Test
    func keyboardLayoutCreatesAndConfiguresGuide() throws {
        let host = UIView(frame: view.bounds)
        let layout = try #require(host.keyboardLayout as? KeyboardLayoutGuide)
        #expect(layout.identifier == "KeyboardLayoutGuide")
        #expect(host.layoutGuides.contains { $0 === layout })
        #expect(layout.heightConstraint != nil)
    }

    @Test
    func keyboardLayoutReusesExistingGuide() {
        let host = UIView(frame: view.bounds)
        let first = host.keyboardLayout
        #expect(first === host.keyboardLayout)
        #expect(host.layoutGuides.filter { $0.identifier == "KeyboardLayoutGuide" }.count == 1)
    }

    @Test
    func showingKeyboardCachesScreenFrameAndAdjustsHeight() {
        withEmptyCache {
            guide.setUp()
            #expect(guide.heightConstraint?.constant == 0)
            postFrame(keyboardFrame)

            #expect(SKKeyboard.shared.lastKeyboardFrame(for: nil) == keyboardFrame)
            #expect(guide.heightConstraint?.constant == 216)
        }
    }

    @Test
    func newlyAttachedGuideRecomputesHeightForItsOwnView() {
        withEmptyCache {
            guide.setUp()
            postFrame(keyboardFrame)
            #expect(guide.heightConstraint?.constant == 216)

            let shorterView = UIView(frame: CGRect(x: 0, y: 0, width: 320, height: 540))
            let secondGuide = KeyboardLayoutGuide(notificationCenter: center)
            shorterView.addLayoutGuide(secondGuide)
            secondGuide.setUp()

            #expect(secondGuide.heightConstraint?.constant == 116)
        }
    }

    @Test
    func windowHostedGuideAccountsForTheBottomSafeArea() {
        let window = UIWindow(frame: view.bounds)
        window.addSubview(view)
        let scene = window.windowScene
        withEmptyCache(for: scene) {
            guide.setUp()
            postFrame(keyboardFrame, screen: scene?.screen)

            #expect(SKKeyboard.shared.lastKeyboardFrame(for: scene) == keyboardFrame)
            #expect(guide.heightConstraint?.constant == 216 - view.safeAreaInsets.bottom)
        }
    }

    @Test
    func sceneCachesAreIndependentOfEachOtherAndTheFallback() {
        withEmptyCache {
            // The cache keys scenes by object identity, independent of their window hierarchy.
            let firstScene = NSObject()
            let secondScene = NSObject()
            let cache = SKKeyboard.shared
            defer {
                cache.setLastKeyboardFrame(nil, for: firstScene)
                cache.setLastKeyboardFrame(nil, for: secondScene)
            }

            let secondFrame = keyboardFrame.offsetBy(dx: 0, dy: -50)
            let fallback = keyboardFrame.offsetBy(dx: 0, dy: 30)
            cache.setLastKeyboardFrame(fallback, for: nil)
            cache.setLastKeyboardFrame(keyboardFrame, for: firstScene)
            #expect(cache.lastKeyboardFrame(for: secondScene) == nil)
            cache.setLastKeyboardFrame(secondFrame, for: secondScene)
            #expect(cache.lastKeyboardFrame(for: firstScene) == keyboardFrame)

            cache.setLastKeyboardFrame(nil, for: firstScene)
            #expect(cache.lastKeyboardFrame(for: firstScene) == nil)
            #expect(cache.lastKeyboardFrame(for: secondScene) == secondFrame)
            #expect(cache.lastKeyboardFrame(for: nil) == fallback)
        }
    }

    @Test
    func missingDurationPreservesHeightAndCachedFrame() throws {
        try withEmptyCache {
            guide.setUp()
            postFrame(keyboardFrame)
            try #require(guide.heightConstraint?.constant == 216)

            center.post(name: UIResponder.keyboardWillChangeFrameNotification, object: nil, userInfo: [
                UIResponder.keyboardFrameEndUserInfoKey: NSValue(cgRect: keyboardFrame.offsetBy(dx: 0, dy: 100))
            ])

            #expect(guide.heightConstraint?.constant == 216)
            #expect(SKKeyboard.shared.lastKeyboardFrame(for: nil) == keyboardFrame)
        }
    }

    @Test
    func zeroDurationUpdatesHeightImmediately() {
        withEmptyCache {
            guide.setUp()
            let initialPasses = view.layoutRequests
            postFrame(keyboardFrame, userInfo: [UIResponder.keyboardAnimationDurationUserInfoKey: CGFloat.zero])

            #expect(guide.heightConstraint?.constant == 216)
            #expect(SKKeyboard.shared.lastKeyboardFrame(for: nil) == keyboardFrame)
            #expect(view.layoutRequests == initialPasses)
        }
    }

    @Test
    func resolvingKeyboardLayoutForNonViewReturnsAnUnattachedGuide() {
        let layout = UILayoutGuide().layout
        let resolved = layout.resolveKeyboardLayoutGuide()
        #expect(resolved.owningView == nil)
        #expect(resolved.heightConstraint == nil)
    }

    @Test
    func detachedGuideCachesFrameUntilAttached() {
        withEmptyCache {
            view.removeLayoutGuide(guide)
            guide.setUp()
            postFrame(keyboardFrame)

            #expect(guide.owningView == nil)
            #expect(guide.heightConstraint == nil)
            #expect(SKKeyboard.shared.lastKeyboardFrame(for: nil) == keyboardFrame)

            view.addLayoutGuide(guide)
            guide.setUp()
            #expect(guide.heightConstraint?.constant == 216)
        }
    }

    @Test
    func floatingKeyboardUsesDistanceToKeyboardTop() {
        withEmptyCache {
            guide.setUp()
            let floatingFrame = CGRect(x: 50, y: 240, width: 320, height: 290)
            postFrame(floatingFrame)

            #expect(SKKeyboard.shared.lastKeyboardFrame(for: nil) == floatingFrame)
            #expect(guide.heightConstraint?.constant == 400)
        }
    }

    @Test
    func hidingKeyboardClearsFrameAndResetsHeight() throws {
        try withEmptyCache {
            guide.setUp()
            postFrame(keyboardFrame)
            try #require(guide.heightConstraint?.constant == 216)

            center.post(name: UIResponder.keyboardWillHideNotification, object: nil, userInfo: [
                UIResponder.keyboardFrameEndUserInfoKey: NSValue(cgRect: keyboardFrame),
                UIResponder.keyboardAnimationDurationUserInfoKey: CGFloat(0.25)
            ])

            #expect(SKKeyboard.shared.lastKeyboardFrame(for: nil) == nil)
            #expect(guide.heightConstraint?.constant == 0)
        }
    }

    @Test(arguments: [(true, CGFloat(216)), (false, CGFloat.zero)])
    func onlyLocalKeyboardsMoveTheGuide(isLocal: Bool, expectedHeight: CGFloat) {
        withEmptyCache {
            guide.setUp()
            postFrame(keyboardFrame, userInfo: [UIResponder.keyboardIsLocalUserInfoKey: isLocal])

            let expectedFrame = isLocal ? keyboardFrame : nil
            #expect(SKKeyboard.shared.lastKeyboardFrame(for: nil) == expectedFrame)
            #expect(guide.heightConstraint?.constant == expectedHeight)
        }
    }

    @Test
    func offscreenGuideStillProcessesKeyboardNotifications() {
        withEmptyCache {
            // The view intersects its parent but lies outside its grandparent.
            let grandparent = UIView(frame: CGRect(x: 0, y: 0, width: 50, height: 50))
            let parent = UIView(frame: CGRect(x: 100, y: 100, width: 200, height: 200))
            grandparent.addSubview(parent)
            parent.addSubview(view)
            view.frame = grandparent.bounds
            guide.setUp()
            postFrame(keyboardFrame)

            #expect(SKKeyboard.shared.lastKeyboardFrame(for: nil) == keyboardFrame)
            #expect(guide.heightConstraint != nil)
        }
    }

    @Test
    func missingEndFramePreservesCachedFrameAndHeight() throws {
        try withEmptyCache {
            guide.setUp()
            postFrame(keyboardFrame)
            try #require(guide.heightConstraint?.constant == 216)

            center.post(name: UIResponder.keyboardWillChangeFrameNotification, object: nil, userInfo: [
                UIResponder.keyboardAnimationDurationUserInfoKey: CGFloat(0.25)
            ])

            #expect(SKKeyboard.shared.lastKeyboardFrame(for: nil) == keyboardFrame)
            #expect(guide.heightConstraint?.constant == 216)
        }
    }

    @Test
    func animationCurveUsesKeyboardCurveBits() {
        let notification = Notification(
            name: UIResponder.keyboardWillChangeFrameNotification,
            userInfo: [UIResponder.keyboardAnimationCurveUserInfoKey: UInt(7)]
        )
        #expect(notification.animationCurve == UIView.AnimationOptions(rawValue: UInt(7) << 16))
    }

    @Test
    func missingAnimationCurveDefaultsToEaseInOut() {
        let notification = Notification(name: UIResponder.keyboardWillChangeFrameNotification)
        #expect(notification.animationCurve == .curveEaseInOut)
    }

    @Test
    func deinitRemovesObserverExactlyOnce() throws {
        let spy = NotificationCenterSpy()
        var observedGuide: KeyboardLayoutGuide? = KeyboardLayoutGuide(notificationCenter: spy)
        let identifier = try #require(observedGuide.map(ObjectIdentifier.init))

        observedGuide = nil

        #expect(spy.removedObservers == [identifier])
    }
}

private final class LayoutTrackingView: UIView {
    private(set) var layoutRequests = 0

    override func layoutIfNeeded() {
        layoutRequests += 1
        super.layoutIfNeeded()
    }
}

// NotificationCenter requires subclasses to restate its conformance. The lock
// protects every access to the spy's only mutable state.
private final class NotificationCenterSpy: NotificationCenter, @unchecked Sendable {

    private let lock = NSLock()
    private var observers: [ObjectIdentifier] = []

    var removedObservers: [ObjectIdentifier] {
        lock.withLock { observers }
    }

    override func removeObserver(_ observer: Any) {
        let identifier = ObjectIdentifier(observer as AnyObject)
        lock.withLock { observers.append(identifier) }

        super.removeObserver(observer)
    }
}

#endif
