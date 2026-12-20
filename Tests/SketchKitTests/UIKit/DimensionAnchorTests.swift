#if canImport(UIKit)
import Testing
import UIKit

import SketchKit

@MainActor
struct DimensionAnchorTests {
    private func checkConstant(
        _ item: LayoutItem,
        _ attribute: NSLayoutConstraint.Attribute,
        _ relation: NSLayoutConstraint.Relation,
        sourceLocation: SourceLocation = #_sourceLocation,
        apply: @MainActor (Constrainable) -> Void
    ) throws {
        let fixture = LayoutFixture(item)
        fixture.layout.applyConstraint(apply)

        if let view = fixture.view {
            view.layoutIfNeeded()
            let size = attribute == .width ? view.frame.width : view.frame.height
            #expect(size == 20, sourceLocation: sourceLocation)
        }

        #expect(fixture.localConstraints.count == 1, sourceLocation: sourceLocation)
        let constraint = try #require(fixture.localConstraints.first, sourceLocation: sourceLocation)
        #expect(constraint.isActive, sourceLocation: sourceLocation)
        #expect(constraint.constant == 20, sourceLocation: sourceLocation)
        #expect(constraint.firstAttribute == attribute, sourceLocation: sourceLocation)
        #expect(constraint.relation == relation, sourceLocation: sourceLocation)
    }

    private func checkRelative(
        _ item: LayoutItem,
        _ attribute: NSLayoutConstraint.Attribute,
        _ relation: NSLayoutConstraint.Relation,
        sourceLocation: SourceLocation = #_sourceLocation,
        apply: @MainActor (Constrainable, UIView) -> Void
    ) throws {
        let fixture = LayoutFixture(item)
        let container = fixture.container
        let target: UIView
        if item == .view {
            target = UIView(frame: CGRect(x: 0, y: 0, width: 20, height: 20))
            container.addSubview(target)
        } else {
            target = container
        }

        fixture.layout.applyConstraint { apply($0, target) }

        if let view = fixture.view {
            container.layoutIfNeeded()
            let size = attribute == .width ? view.frame.width : view.frame.height
            #expect(size == 20, sourceLocation: sourceLocation)
            #expect(container.constraints.count == 5, sourceLocation: sourceLocation)
            let width = container.constraints.first { $0.firstAttribute == .width }
            #expect(width?.constant == 20, sourceLocation: sourceLocation)
        } else {
            #expect(container.constraints.count == 1, sourceLocation: sourceLocation)
        }
        let anchor = try #require(container.constraints.first { $0.secondAttribute == attribute },
                                  sourceLocation: sourceLocation)
        #expect(anchor.firstAttribute == attribute, sourceLocation: sourceLocation)
        #expect(anchor.relation == relation, sourceLocation: sourceLocation)
        #expect(anchor.isActive, sourceLocation: sourceLocation)
        if item == .view {
            #expect(anchor.secondItem === target.safeAreaLayoutGuide, sourceLocation: sourceLocation)
        } else {
            #expect(anchor.secondItem === container, sourceLocation: sourceLocation)
        }
    }

    @Test(arguments: LayoutItem.allCases)
    func widthEqualToConstant(_ item: LayoutItem) throws {
        try checkConstant(item, .width, .equal) {
            $0.widthAnchor(equalToConstant: 20)
        }
    }

    @Test(arguments: LayoutItem.allCases)
    func widthEqualToAnchor(_ item: LayoutItem) throws {
        try checkRelative(item, .width, .equal) { subject, target in
            let anchor = item == .view ? target.safeWidthAnchor : target.widthAnchor
            subject.widthAnchor(equalTo: anchor)
        }
    }

    @Test(arguments: LayoutItem.allCases)
    func widthGreaterThanOrEqualToConstant(_ item: LayoutItem) throws {
        try checkConstant(item, .width, .greaterThanOrEqual) {
            $0.widthAnchor(greaterThanOrEqualToConstant: 20)
        }
    }

    @Test(arguments: LayoutItem.allCases)
    func widthGreaterThanOrEqualToAnchor(_ item: LayoutItem) throws {
        try checkRelative(item, .width, .greaterThanOrEqual) { subject, target in
            let anchor = item == .view ? target.safeWidthAnchor : target.widthAnchor
            subject.widthAnchor(greaterThanOrEqualTo: anchor)
        }
    }

    @Test(arguments: LayoutItem.allCases)
    func widthLessThanOrEqualToConstant(_ item: LayoutItem) throws {
        try checkConstant(item, .width, .lessThanOrEqual) {
            $0.widthAnchor(lessThanOrEqualToConstant: 20)
        }
    }

    @Test(arguments: LayoutItem.allCases)
    func widthLessThanOrEqualToAnchor(_ item: LayoutItem) throws {
        try checkRelative(item, .width, .lessThanOrEqual) { subject, target in
            let anchor = item == .view ? target.safeWidthAnchor : target.widthAnchor
            subject.widthAnchor(lessThanOrEqualTo: anchor)
        }
    }

    @Test(arguments: LayoutItem.allCases)
    func heightEqualToConstant(_ item: LayoutItem) throws {
        try checkConstant(item, .height, .equal) {
            $0.heightAnchor(equalToConstant: 20)
        }
    }

    @Test(arguments: LayoutItem.allCases)
    func heightEqualToAnchor(_ item: LayoutItem) throws {
        try checkRelative(item, .height, .equal) { subject, target in
            let anchor = item == .view ? target.safeHeightAnchor : target.heightAnchor
            subject.heightAnchor(equalTo: anchor)
        }
    }

    @Test(arguments: LayoutItem.allCases)
    func heightGreaterThanOrEqualToConstant(_ item: LayoutItem) throws {
        try checkConstant(item, .height, .greaterThanOrEqual) {
            $0.heightAnchor(greaterThanOrEqualToConstant: 20)
        }
    }

    @Test(arguments: LayoutItem.allCases)
    func heightGreaterThanOrEqualToAnchor(_ item: LayoutItem) throws {
        try checkRelative(item, .height, .greaterThanOrEqual) { subject, target in
            let anchor = item == .view ? target.safeHeightAnchor : target.heightAnchor
            subject.heightAnchor(greaterThanOrEqualTo: anchor)
        }
    }

    @Test(arguments: LayoutItem.allCases)
    func heightLessThanOrEqualToConstant(_ item: LayoutItem) throws {
        try checkConstant(item, .height, .lessThanOrEqual) {
            $0.heightAnchor(lessThanOrEqualToConstant: 20)
        }
    }

    @Test(arguments: LayoutItem.allCases)
    func heightLessThanOrEqualToAnchor(_ item: LayoutItem) throws {
        try checkRelative(item, .height, .lessThanOrEqual) { subject, target in
            let anchor = item == .view ? target.safeHeightAnchor : target.heightAnchor
            subject.heightAnchor(lessThanOrEqualTo: anchor)
        }
    }

    // A required bound from a sibling takes precedence over the preferred size.
    @Test
    func siblingSetsMinimumWidth() throws {
        let fixture = LayoutFixture(.view)
        let view = try #require(fixture.view)
        let sibling = UIView(frame: CGRect(x: 0, y: 0, width: 20, height: 20))
        fixture.container.addSubview(sibling)

        fixture.layout.applyConstraint {
            $0.widthAnchor(greaterThanOrEqualTo: sibling.widthAnchor)
            $0.widthAnchor(equalToConstant: 10, priority: .defaultHigh)
        }
        view.layoutIfNeeded()

        #expect(view.constraints.count == 1)
        #expect(view.constraints.first?.constant == 10)
        #expect(view.frame.width == 20)
    }

    @Test
    func siblingSetsMaximumWidth() throws {
        let fixture = LayoutFixture(.view)
        let view = try #require(fixture.view)
        let sibling = UIView(frame: CGRect(x: 0, y: 0, width: 20, height: 20))
        fixture.container.addSubview(sibling)

        fixture.layout.applyConstraint {
            $0.widthAnchor(lessThanOrEqualTo: sibling.widthAnchor)
            $0.widthAnchor(equalToConstant: 30, priority: .defaultHigh)
        }
        view.layoutIfNeeded()

        #expect(view.constraints.count == 1)
        #expect(view.constraints.first?.constant == 30)
        #expect(view.frame.width == 20)
    }

    @Test
    func siblingSetsMinimumHeight() throws {
        let fixture = LayoutFixture(.view)
        let view = try #require(fixture.view)
        let sibling = UIView(frame: CGRect(x: 0, y: 0, width: 20, height: 20))
        fixture.container.addSubview(sibling)

        fixture.layout.applyConstraint {
            $0.heightAnchor(greaterThanOrEqualTo: sibling.heightAnchor)
            $0.heightAnchor(equalToConstant: 10, priority: .defaultHigh)
        }
        view.layoutIfNeeded()

        #expect(view.constraints.count == 1)
        #expect(view.constraints.first?.constant == 10)
        #expect(view.frame.height == 20)
    }

    @Test
    func siblingSetsMaximumHeight() throws {
        let fixture = LayoutFixture(.view)
        let view = try #require(fixture.view)
        let sibling = UIView(frame: CGRect(x: 0, y: 0, width: 20, height: 20))
        fixture.container.addSubview(sibling)

        fixture.layout.applyConstraint {
            $0.heightAnchor(lessThanOrEqualTo: sibling.heightAnchor)
            $0.heightAnchor(equalToConstant: 30, priority: .defaultHigh)
        }
        view.layoutIfNeeded()

        #expect(view.constraints.count == 1)
        #expect(view.constraints.first?.constant == 30)
        #expect(view.frame.height == 20)
    }
}
#endif
