//
//  Anchors+SafeArea.swift
//  SketchKit
//
//  Created by Diogo Autilio on 04/10/19.
//  Copyright (c) 2021 Anykey Entertainment. All rights reserved.
//

#if os(OSX)
import AppKit
#else
import UIKit
#endif

public extension View {

    /// The anchor for the top edge of the view’s safe area.
    var safeTopAnchor: NSLayoutYAxisAnchor {
        safeAreaLayoutGuide.topAnchor
    }

    /// The anchor for the bottom edge of the view’s safe area.
    var safeBottomAnchor: NSLayoutYAxisAnchor {
        safeAreaLayoutGuide.bottomAnchor
    }

    /// The anchor for the leading edge of the view’s safe area.
    var safeLeadingAnchor: NSLayoutXAxisAnchor {
        safeAreaLayoutGuide.leadingAnchor
    }

    /// The anchor for the left edge of the view’s safe area.
    var safeLeftAnchor: NSLayoutXAxisAnchor {
        safeAreaLayoutGuide.leftAnchor
    }

    /// The anchor for the trailing edge of the view’s safe area.
    var safeTrailingAnchor: NSLayoutXAxisAnchor {
        safeAreaLayoutGuide.trailingAnchor
    }

    /// The anchor for the right edge of the view’s safe area.
    var safeRightAnchor: NSLayoutXAxisAnchor {
        safeAreaLayoutGuide.rightAnchor
    }

    /// The anchor for the horizontal center of the view’s safe area.
    var safeCenterXAnchor: NSLayoutXAxisAnchor {
        safeAreaLayoutGuide.centerXAnchor
    }

    /// The anchor for the vertical center of the view’s safe area.
    var safeCenterYAnchor: NSLayoutYAxisAnchor {
        safeAreaLayoutGuide.centerYAnchor
    }

    /// The anchor for the width of the view’s safe area.
    var safeWidthAnchor: NSLayoutDimension {
        safeAreaLayoutGuide.widthAnchor
    }

    /// The anchor for the height of the view’s safe area.
    var safeHeightAnchor: NSLayoutDimension {
        safeAreaLayoutGuide.heightAnchor
    }
}
