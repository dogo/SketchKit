#if canImport(AppKit) && !canImport(UIKit)
import AppKit
import XCTest

@testable import SketchKit

@MainActor
final class AppKitLayoutTests: XCTestCase {

    func testViewLayoutAppliesConstraintsAndDisablesAutoresizingMask() {
        let container = View(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
        let child = View(frame: .zero)
        container.addSubview(child)

        var topConstraint: NSLayoutConstraint?
        var leadingConstraint: NSLayoutConstraint?

        child.layout.applyConstraint { view in
            topConstraint = view.topAnchor(equalTo: container.topAnchor, constant: 12)
            leadingConstraint = view.leadingAnchor(equalTo: container.leadingAnchor, constant: 8)
        }

        XCTAssertFalse(child.translatesAutoresizingMaskIntoConstraints)
        XCTAssertTrue(topConstraint?.isActive ?? false)
        XCTAssertEqual(topConstraint?.constant, 12)
        XCTAssertTrue(leadingConstraint?.isActive ?? false)
        XCTAssertEqual(leadingConstraint?.constant, 8)
    }

    func testLayoutGuideLayoutAppliesConstraints() {
        let container = View()
        let layoutGuide = LayoutGuide()
        container.addLayoutGuide(layoutGuide)

        var widthConstraint: NSLayoutConstraint?

        layoutGuide.layout.applyConstraint { guide in
            widthConstraint = guide.widthAnchor(equalToConstant: 44)
        }

        XCTAssertTrue(widthConstraint?.isActive ?? false)
        XCTAssertEqual(widthConstraint?.constant, 44)
    }
}
#endif
