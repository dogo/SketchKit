#if canImport(AppKit) && !canImport(UIKit)
import AppKit
import Testing

import SketchKit

@MainActor
struct AppKitLayoutTests {
    @Test
    func viewLayoutActivatesConstraintsAndDisablesAutoresizingMask() throws {
        let container = View(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
        let child = View(frame: .zero)
        container.addSubview(child)

        var topConstraint: NSLayoutConstraint?
        var leadingConstraint: NSLayoutConstraint?
        child.layout.applyConstraint { view in
            topConstraint = view.topAnchor(equalTo: container.topAnchor, constant: 12)
            leadingConstraint = view.leadingAnchor(equalTo: container.leadingAnchor, constant: 8)
        }

        #expect(!child.translatesAutoresizingMaskIntoConstraints)
        let top = try #require(topConstraint)
        let leading = try #require(leadingConstraint)
        #expect(top.isActive)
        #expect(top.constant == 12)
        #expect(leading.isActive)
        #expect(leading.constant == 8)
    }

    @Test
    func layoutGuideActivatesWidthConstraint() throws {
        let container = View()
        let layoutGuide = LayoutGuide()
        container.addLayoutGuide(layoutGuide)

        var widthConstraint: NSLayoutConstraint?
        layoutGuide.layout.applyConstraint { guide in
            widthConstraint = guide.widthAnchor(equalToConstant: 44)
        }

        let width = try #require(widthConstraint)
        #expect(width.isActive)
        #expect(width.constant == 44)
    }
}
#endif
