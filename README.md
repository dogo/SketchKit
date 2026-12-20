<img src="/images/SketchKit-Full.png" alt="" />

![Build Status](https://github.com/dogo/SketchKit/workflows/Testing/badge.svg)
[![Swift Versions](https://img.shields.io/endpoint?url=https%3A%2F%2Fswiftpackageindex.com%2Fapi%2Fpackages%2Fdogo%2FSketchKit%2Fbadge%3Ftype%3Dswift-versions)](https://swiftpackageindex.com/dogo/SketchKit)
[![Platforms](https://img.shields.io/endpoint?url=https%3A%2F%2Fswiftpackageindex.com%2Fapi%2Fpackages%2Fdogo%2FSketchKit%2Fbadge%3Ftype%3Dplatforms)](https://swiftpackageindex.com/dogo/SketchKit)
[![codecov](https://codecov.io/gh/dogo/SketchKit/branch/develop/graph/badge.svg)](https://codecov.io/gh/dogo/SketchKit)
[![SPM compatible](https://img.shields.io/badge/SPM-compatible-brightgreen)](https://swift.org/package-manager)
[![Carthage compatible](https://img.shields.io/badge/Carthage-compatible-4BC51D.svg?style=flat)](https://github.com/Carthage/Carthage)
[![License](https://img.shields.io/github/license/dogo/SketchKit.svg)](https://github.com/dogo/SketchKit/blob/develop/LICENSE)

SketchKit is a lightweight, powerful and pure-Swift auto layout library, you can set up your constraints with a simple and intuitive code without any stringly typing.

In short, it allows you to replace this:

```Swift
newView.translatesAutoresizingMaskIntoConstraints = false

addConstraint(NSLayoutConstraint(
              item: newView,
              attribute: NSLayoutConstraint.Attribute.centerX,
              relatedBy: NSLayoutConstraint.Relation.equal,
              toItem: view,
              attribute: NSLayoutConstraint.Attribute.centerX,
              multiplier: 1,
              constant: 0))
```

or

```Swift
newView.centerXAnchor.constraint(equalTo: view.centerXAnchor).isActive = true
```

with this

```Swift
// It's NOT necessary: newView.translatesAutoresizingMaskIntoConstraints = false
newView.layout.applyConstraint { view in
    view.centerXAnchor(equalTo: self.view.centerXAnchor)
    view.centerYAnchor(equalTo: self.view.centerYAnchor)
}
```

## Keyboard Layout Guide

The iOS-only `KeyboardLayoutGuide` allows you to align your views relative to the keyboard in a native way, without observing notifications or calculating keyboard heights manually.

### Basic usage

```swift
override func viewDidLoad() {
    super.viewDidLoad()

    // Pin your button to the keyboard
    button.layout.applyConstraint { button in
        button.bottomAnchor(equalTo: view.keyboardLayout.topAnchor)
    }
}
```

In the example above, the button will always be anchored to the top of the keyboard, automatically adjusting when the keyboard appears or disappears.

The guide anchors to the bottom of the view’s safe area. When the keyboard hides, the button returns to that edge.

## Requirements for SketchKit 3

- Swift 6.0 or later
- iOS 15+, tvOS 15+ or macOS 12+

### Upgrading from 2.x

If you installed SketchKit through a Podfile, remove its entry before adding the Swift package. Existing `import SketchKit` statements stay the same.

Layout operations run on the main actor. Mark helpers that configure constraints with `@MainActor` if they run outside a view or view controller. Projects targeting older systems can stay on SketchKit 2.x.

## Installation

### Swift Package Manager

In Xcode, choose **File → Add Package Dependencies** and enter `https://github.com/dogo/SketchKit.git`. Select the SketchKit library for your target.

For a Swift package, add SketchKit to the package and target dependencies in `Package.swift`:

```swift
// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "MyApp",
    platforms: [.iOS(.v15), .tvOS(.v15), .macOS(.v12)],
    dependencies: [
        .package(url: "https://github.com/dogo/SketchKit.git", from: "3.0.0")
    ],
    targets: [
        .target(name: "MyApp", dependencies: ["SketchKit"])
    ]
)
```

### [Carthage](https://github.com/Carthage/Carthage)

```
github "dogo/SketchKit"
```

## Usage

### Quick Start

```swift
import SketchKit
import UIKit

final class MyViewController: UIViewController {

    let myView: UIView = {
        let view = UIView(frame: .zero)
        view.backgroundColor = .red
        return view
    }()

    override func viewDidLoad() {
        super.viewDidLoad()

        self.view.addSubview(myView)

        myView.layout.applyConstraint { view in
            view.topAnchor(equalTo: self.view.topAnchor)
            view.leadingAnchor(equalTo: self.view.leadingAnchor)
            view.bottomAnchor(equalTo: self.view.bottomAnchor)
            view.trailingAnchor(equalTo: self.view.trailingAnchor)
        }
    }
}
```

## Documentation
The project documentation can be found ([here](https://dogo.github.io/SketchKit/documentation/sketchkit)).

## Credits

- Nicholas Babo ([@NickBabo](https://github.com/NickBabo)) thank you for the SketchKit logo,

## License

SketchKit is released under the MIT license. See LICENSE for details.
