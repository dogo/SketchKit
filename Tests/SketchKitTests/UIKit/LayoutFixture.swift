#if canImport(UIKit)
import UIKit

import SketchKit

enum LayoutItem: CaseIterable {
    case view
    case layoutGuide
}

/// Owns the view hierarchy for a single test case.
@MainActor
struct LayoutFixture {
    let container: UIView
    let view: UIView?
    let layout: SketchKitDSL

    init(_ item: LayoutItem) {
        switch item {
        case .view:
            let child = UIView()
            container = UIView()
            container.addSubview(child)
            view = child
            layout = child.layout
        case .layoutGuide:
            let guide = UILayoutGuide()
            container = UIScrollView()
            container.addLayoutGuide(guide)
            view = nil
            layout = guide.layout
        }
    }

    // Constant dimensions and aspect ratios belong to the view itself, or
    // to the owning view when the subject is a layout guide.
    var localConstraints: [NSLayoutConstraint] {
        (view ?? container).constraints
    }
}
#endif
