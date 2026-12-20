#if canImport(UIKit)
//
//  CenterAnchorTests.swift
//  SketchKitTests
//
//  Created by Diogo Autilio on 04/10/19.
//  Copyright (c) 2019 Anykey Entertainment. All rights reserved.
//

import UIKit
import XCTest

@testable import SketchKit

@MainActor
final class CenterAnchorTests: XCTestCase {

    private lazy var container = UIView()

    // MARK: - CenterXAnchor equalTo

    func testCenterXAnchor() {

        let view = UIView()
        self.container.addSubview(view)

        view.layout.applyConstraint { view in
            view.centerXAnchor(equalTo: self.container.centerXAnchor, constant: 10)
        }

        let constraints = self.container.constraints

        XCTAssertEqual(constraints.count, 1, "Should have 1 constraint installed")
        XCTAssertEqual(constraints[0].constant, 10, "Should be 10")
        XCTAssertEqual(constraints[0].relation, .equal, "Should be equal")
    }

    // MARK: - CenterYAnchor equalTo

    func testCenterYAnchorTests() {

        let view = UIView()
        self.container.addSubview(view)

        view.layout.applyConstraint { view in
            view.centerYAnchor(equalTo: self.container.centerYAnchor, constant: 10)
        }

        let constraints = self.container.constraints

        XCTAssertEqual(constraints.count, 1, "Should have 1 constraint installed")
        XCTAssertEqual(constraints[0].constant, 10, "Should be 10")
        XCTAssertEqual(constraints[0].relation, .equal, "Should be equal")
    }
}

#endif
