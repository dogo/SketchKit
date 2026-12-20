import Testing
#if canImport(UIKit)
import UIKit
#else
import AppKit
#endif

import SketchKit

@MainActor
struct ConstraintOptionsTests {
    private let priority = LayoutPriority(rawValue: 612)

    @Test(arguments: LayoutItem.allCases)
    func customPriorityAppliesToPositionAndSize(_ item: LayoutItem) {
        let fixture = LayoutFixture(item)
        fixture.layout.applyConstraint { subject in
            let top = subject.topAnchor(equalTo: fixture.container.topAnchor, priority: priority)
            let center = subject.centerXAnchor(equalTo: fixture.container.centerXAnchor, priority: priority)
            let width = subject.widthAnchor(equalToConstant: 40, priority: priority)
            let height = subject.heightAnchor(lessThanOrEqualToConstant: 80, priority: priority)

            #expect(top.priority == priority)
            #expect(center.priority == priority)
            #expect(width.priority == priority)
            #expect(height.priority == priority)
        }
    }

    @Test(arguments: LayoutItem.allCases)
    func relativeWidthPreservesMultiplierAndPriority(_ item: LayoutItem) {
        let fixture = LayoutFixture(item)
        let width = fixture.container.widthAnchor
        fixture.layout.applyConstraint { subject in
            let equal = subject.widthAnchor(equalTo: width, priority: priority, multiplier: 0.5)
            let minimum = subject.widthAnchor(greaterThanOrEqualTo: width, priority: priority, multiplier: 0.25)
            let maximum = subject.widthAnchor(lessThanOrEqualTo: width, priority: priority, multiplier: 0.75)

            #expect(equal.multiplier == 0.5)
            #expect(minimum.multiplier == 0.25)
            #expect(maximum.multiplier == 0.75)
            #expect([equal, minimum, maximum].allSatisfy { $0.priority == priority && $0.isActive })
        }
    }

    @Test(arguments: LayoutItem.allCases)
    func relativeHeightPreservesMultiplierAndPriority(_ item: LayoutItem) {
        let fixture = LayoutFixture(item)
        let height = fixture.container.heightAnchor
        fixture.layout.applyConstraint { subject in
            let equal = subject.heightAnchor(equalTo: height, priority: priority, multiplier: 1.5)
            let minimum = subject.heightAnchor(greaterThanOrEqualTo: height, priority: priority, multiplier: 1.25)
            let maximum = subject.heightAnchor(lessThanOrEqualTo: height, priority: priority, multiplier: 1.75)

            #expect(equal.multiplier == 1.5)
            #expect(minimum.multiplier == 1.25)
            #expect(maximum.multiplier == 1.75)
            #expect([equal, minimum, maximum].allSatisfy { $0.priority == priority && $0.isActive })
        }
    }
}
