import Testing
#if canImport(UIKit)
import UIKit
#else
import AppKit
#endif

import SketchKit

@MainActor
struct LayoutAdditionsTests {
    @Test(arguments: LayoutItem.allCases)
    func defaultInsets(_ item: LayoutItem) {
        let fixture = LayoutFixture(item)
        fixture.layout.applyConstraint { $0.inset(to: fixture.container) }

        checkInsets(fixture.containerConstraints, constants: [0, 0, 0, 0])
    }

    @Test(arguments: LayoutItem.allCases)
    func customInsets(_ item: LayoutItem) {
        let fixture = LayoutFixture(item)
        let insets = EdgeInsets(top: 10, left: 20, bottom: 30, right: 40)
        fixture.layout.applyConstraint { $0.inset(to: fixture.container, withInset: insets) }

        checkInsets(fixture.containerConstraints, constants: [10, -30, 20, -40])
    }

    private func checkInsets(
        _ constraints: [NSLayoutConstraint],
        constants: [CGFloat],
        sourceLocation: SourceLocation = #_sourceLocation
    ) {
        #expect(constraints.map(\.firstAttribute) == [.top, .bottom, .leading, .trailing], sourceLocation: sourceLocation)
        #expect(constraints.map(\.constant) == constants, sourceLocation: sourceLocation)
        #expect(constraints.allSatisfy { $0.isActive && $0.relation == .equal }, sourceLocation: sourceLocation)
    }

    @Test(arguments: LayoutItem.allCases)
    func aspectRatio(_ item: LayoutItem) throws {
        let fixture = LayoutFixture(item)
        fixture.layout.applyConstraint { $0.aspectRatio(constant: 250 / 2) }

        #expect(fixture.localConstraints.count == 1)
        let constraint = try #require(fixture.localConstraints.first)
        #expect(constraint.multiplier == 125)
        #expect(constraint.firstAttribute == .width)
        #expect(constraint.secondAttribute == .height)
        #expect(constraint.relation == .equal)
        #expect(constraint.isActive)
    }
}
