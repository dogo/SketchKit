#if canImport(UIKit)
import UIKit
#else
import AppKit
#endif

import SketchKit

enum LayoutItem: CaseIterable {
    case view
    case layoutGuide
}

/// Owns the view hierarchy for a single test case.
@MainActor
struct LayoutFixture {
    let container: View
    private let subject: AnyObject
    let layout: SketchKitDSL
    var view: View? { subject as? View }

    init(_ item: LayoutItem) {
        switch item {
        case .view:
            let child = View()
            container = View()
            container.addSubview(child)
            subject = child
            layout = child.layout
        case .layoutGuide:
            let guide = LayoutGuide()
            #if canImport(UIKit)
            container = UIScrollView()
            #else
            container = View()
            #endif
            container.addLayoutGuide(guide)
            subject = guide
            layout = guide.layout
        }
    }

    func layoutIfNeeded() {
        #if canImport(UIKit)
        container.layoutIfNeeded()
        #else
        container.layoutSubtreeIfNeeded()
        #endif
    }

    // Both frameworks can install their own safe-area and autoresizing constraints.
    var containerConstraints: [NSLayoutConstraint] {
        container.constraints.filter { $0.firstItem === subject }
    }

    // Constant dimensions and aspect ratios belong to the view itself, or
    // to the owning view when the subject is a layout guide.
    var localConstraints: [NSLayoutConstraint] {
        view?.constraints ?? containerConstraints
    }
}
