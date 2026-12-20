import Testing
#if canImport(UIKit)
import UIKit
#else
import AppKit
#endif

import SketchKit

@MainActor
struct PositionAnchorTests {
    enum Placement: CaseIterable {
        case view
        case safeArea
        case layoutGuide
    }

    private func check(
        _ placement: Placement,
        _ attribute: NSLayoutConstraint.Attribute,
        _ relation: NSLayoutConstraint.Relation,
        sourceLocation: SourceLocation = #_sourceLocation,
        apply: @MainActor (Constrainable, View) -> Void
    ) throws {
        let fixture = LayoutFixture(placement == .layoutGuide ? .layoutGuide : .view)
        let container = fixture.container
        let isCenter = attribute == .centerX || attribute == .centerY
        let target: View
        if isCenter || placement == .layoutGuide {
            target = container
        } else {
            target = View()
            container.addSubview(target)
        }

        fixture.layout.applyConstraint { apply($0, target) }

        let constraints = fixture.containerConstraints
        #expect(constraints.count == 1, sourceLocation: sourceLocation)
        let constraint = try #require(constraints.first, sourceLocation: sourceLocation)
        #expect(constraint.firstAttribute == attribute, sourceLocation: sourceLocation)
        #expect(constraint.isActive, sourceLocation: sourceLocation)
        #expect(constraint.constant == 10, sourceLocation: sourceLocation)
        #expect(constraint.relation == relation, sourceLocation: sourceLocation)
        #expect(constraint.secondAttribute == attribute, sourceLocation: sourceLocation)
        if placement == .safeArea {
            #expect(constraint.secondItem === target.safeAreaLayoutGuide, sourceLocation: sourceLocation)
        } else {
            #expect(constraint.secondItem === target, sourceLocation: sourceLocation)
        }
    }

    @Test(arguments: Placement.allCases)
    func topAnchor(_ placement: Placement) throws {
        try check(placement, .top, .equal) { item, target in
            let anchor = placement == .safeArea ? target.safeTopAnchor : target.topAnchor
            item.topAnchor(equalTo: anchor, constant: 10)
        }
    }

    @Test(arguments: Placement.allCases)
    func topAnchorGreaterThanOrEqual(_ placement: Placement) throws {
        try check(placement, .top, .greaterThanOrEqual) { item, target in
            let anchor = placement == .safeArea ? target.safeTopAnchor : target.topAnchor
            item.topAnchor(greaterThanOrEqualTo: anchor, constant: 10)
        }
    }

    @Test(arguments: Placement.allCases)
    func topAnchorLessThanOrEqual(_ placement: Placement) throws {
        try check(placement, .top, .lessThanOrEqual) { item, target in
            let anchor = placement == .safeArea ? target.safeTopAnchor : target.topAnchor
            item.topAnchor(lessThanOrEqualTo: anchor, constant: 10)
        }
    }

    @Test(arguments: Placement.allCases)
    func bottomAnchor(_ placement: Placement) throws {
        try check(placement, .bottom, .equal) { item, target in
            let anchor = placement == .safeArea ? target.safeBottomAnchor : target.bottomAnchor
            item.bottomAnchor(equalTo: anchor, constant: 10)
        }
    }

    @Test(arguments: Placement.allCases)
    func bottomAnchorGreaterThanOrEqual(_ placement: Placement) throws {
        try check(placement, .bottom, .greaterThanOrEqual) { item, target in
            let anchor = placement == .safeArea ? target.safeBottomAnchor : target.bottomAnchor
            item.bottomAnchor(greaterThanOrEqualTo: anchor, constant: 10)
        }
    }

    @Test(arguments: Placement.allCases)
    func bottomAnchorLessThanOrEqual(_ placement: Placement) throws {
        try check(placement, .bottom, .lessThanOrEqual) { item, target in
            let anchor = placement == .safeArea ? target.safeBottomAnchor : target.bottomAnchor
            item.bottomAnchor(lessThanOrEqualTo: anchor, constant: 10)
        }
    }

    @Test(arguments: Placement.allCases)
    func leadingAnchor(_ placement: Placement) throws {
        try check(placement, .leading, .equal) { item, target in
            let anchor = placement == .safeArea ? target.safeLeadingAnchor : target.leadingAnchor
            item.leadingAnchor(equalTo: anchor, constant: 10)
        }
    }

    @Test(arguments: Placement.allCases)
    func leadingAnchorGreaterThanOrEqual(_ placement: Placement) throws {
        try check(placement, .leading, .greaterThanOrEqual) { item, target in
            let anchor = placement == .safeArea ? target.safeLeadingAnchor : target.leadingAnchor
            item.leadingAnchor(greaterThanOrEqualTo: anchor, constant: 10)
        }
    }

    @Test(arguments: Placement.allCases)
    func leadingAnchorLessThanOrEqual(_ placement: Placement) throws {
        try check(placement, .leading, .lessThanOrEqual) { item, target in
            let anchor = placement == .safeArea ? target.safeLeadingAnchor : target.leadingAnchor
            item.leadingAnchor(lessThanOrEqualTo: anchor, constant: 10)
        }
    }

    @Test(arguments: Placement.allCases)
    func trailingAnchor(_ placement: Placement) throws {
        try check(placement, .trailing, .equal) { item, target in
            let anchor = placement == .safeArea ? target.safeTrailingAnchor : target.trailingAnchor
            item.trailingAnchor(equalTo: anchor, constant: 10)
        }
    }

    @Test(arguments: Placement.allCases)
    func trailingAnchorGreaterThanOrEqual(_ placement: Placement) throws {
        try check(placement, .trailing, .greaterThanOrEqual) { item, target in
            let anchor = placement == .safeArea ? target.safeTrailingAnchor : target.trailingAnchor
            item.trailingAnchor(greaterThanOrEqualTo: anchor, constant: 10)
        }
    }

    @Test(arguments: Placement.allCases)
    func trailingAnchorLessThanOrEqual(_ placement: Placement) throws {
        try check(placement, .trailing, .lessThanOrEqual) { item, target in
            let anchor = placement == .safeArea ? target.safeTrailingAnchor : target.trailingAnchor
            item.trailingAnchor(lessThanOrEqualTo: anchor, constant: 10)
        }
    }

    @Test(arguments: Placement.allCases)
    func leftAnchor(_ placement: Placement) throws {
        try check(placement, .left, .equal) { item, target in
            let anchor = placement == .safeArea ? target.safeLeftAnchor : target.leftAnchor
            item.leftAnchor(equalTo: anchor, constant: 10)
        }
    }

    @Test(arguments: Placement.allCases)
    func leftAnchorGreaterThanOrEqual(_ placement: Placement) throws {
        try check(placement, .left, .greaterThanOrEqual) { item, target in
            let anchor = placement == .safeArea ? target.safeLeftAnchor : target.leftAnchor
            item.leftAnchor(greaterThanOrEqualTo: anchor, constant: 10)
        }
    }

    @Test(arguments: Placement.allCases)
    func leftAnchorLessThanOrEqual(_ placement: Placement) throws {
        try check(placement, .left, .lessThanOrEqual) { item, target in
            let anchor = placement == .safeArea ? target.safeLeftAnchor : target.leftAnchor
            item.leftAnchor(lessThanOrEqualTo: anchor, constant: 10)
        }
    }

    @Test(arguments: Placement.allCases)
    func rightAnchor(_ placement: Placement) throws {
        try check(placement, .right, .equal) { item, target in
            let anchor = placement == .safeArea ? target.safeRightAnchor : target.rightAnchor
            item.rightAnchor(equalTo: anchor, constant: 10)
        }
    }

    @Test(arguments: Placement.allCases)
    func rightAnchorGreaterThanOrEqual(_ placement: Placement) throws {
        try check(placement, .right, .greaterThanOrEqual) { item, target in
            let anchor = placement == .safeArea ? target.safeRightAnchor : target.rightAnchor
            item.rightAnchor(greaterThanOrEqualTo: anchor, constant: 10)
        }
    }

    @Test(arguments: Placement.allCases)
    func rightAnchorLessThanOrEqual(_ placement: Placement) throws {
        try check(placement, .right, .lessThanOrEqual) { item, target in
            let anchor = placement == .safeArea ? target.safeRightAnchor : target.rightAnchor
            item.rightAnchor(lessThanOrEqualTo: anchor, constant: 10)
        }
    }

    @Test(arguments: Placement.allCases)
    func centerXAnchor(_ placement: Placement) throws {
        try check(placement, .centerX, .equal) { item, target in
            let anchor = placement == .safeArea ? target.safeCenterXAnchor : target.centerXAnchor
            item.centerXAnchor(equalTo: anchor, constant: 10)
        }
    }

    @Test(arguments: Placement.allCases)
    func centerYAnchor(_ placement: Placement) throws {
        try check(placement, .centerY, .equal) { item, target in
            let anchor = placement == .safeArea ? target.safeCenterYAnchor : target.centerYAnchor
            item.centerYAnchor(equalTo: anchor, constant: 10)
        }
    }
}
