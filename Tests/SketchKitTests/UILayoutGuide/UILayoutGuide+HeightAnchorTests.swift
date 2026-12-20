#if canImport(UIKit)
//
//  UILayoutGuide+HeightAnchorTests.swift
//  SketchKitTests
//
//  Created by Diogo Autilio on 17/10/20.
//

import UIKit
import XCTest

@testable import SketchKit

@MainActor
final class UILayoutGuide_HeightAnchorTests: XCTestCase {

    private lazy var scrollView = UIScrollView()

    // MARK: - HeightAnchor equalToConstant

    func testHeightAnchor() {

        let containerLayoutGuide = UILayoutGuide()
        scrollView.addLayoutGuide(containerLayoutGuide)

        containerLayoutGuide.layout.applyConstraint { guide in
            guide.heightAnchor(equalToConstant: 20)
        }

        let constraints = self.scrollView.constraints

        XCTAssertEqual(constraints.count, 1, "Should have 1 constraint installed")
        XCTAssertEqual(constraints[0].constant, 20, "Should be 10")
        XCTAssertEqual(constraints[0].firstAttribute, .height, "Should be height")
        XCTAssertEqual(constraints[0].relation, .equal, "Should be equal")
    }

    // MARK: - HeightAnchor greaterThanOrEqualToConstant

    func testHeightAnchorGreaterThanOrEqualToConstant() {

        let containerLayoutGuide = UILayoutGuide()
        scrollView.addLayoutGuide(containerLayoutGuide)

        containerLayoutGuide.layout.applyConstraint { guide in
            guide.heightAnchor(greaterThanOrEqualToConstant: 20)
        }

        let constraints = self.scrollView.constraints

        XCTAssertEqual(constraints.count, 1, "Should have 1 constraint installed")
        XCTAssertEqual(constraints[0].constant, 20, "Should be 10")
        XCTAssertEqual(constraints[0].firstAttribute, .height, "Should be height")
        XCTAssertEqual(constraints[0].relation, .greaterThanOrEqual, "Should be greaterThanOrEqual")
    }

    // MARK: - HeightAnchor lessThanOrEqualToConstant

    func testHeightAnchorLessThanOrEqualToConstant() {

        let containerLayoutGuide = UILayoutGuide()
        scrollView.addLayoutGuide(containerLayoutGuide)

        containerLayoutGuide.layout.applyConstraint { guide in
            guide.heightAnchor(lessThanOrEqualToConstant: 20)
        }

        let constraints = self.scrollView.constraints

        XCTAssertEqual(constraints.count, 1, "Should have 1 constraint installed")
        XCTAssertEqual(constraints[0].constant, 20, "Should be 10")
        XCTAssertEqual(constraints[0].firstAttribute, .height, "Should be height")
        XCTAssertEqual(constraints[0].relation, .lessThanOrEqual, "Should be lessThanOrEqual")
    }

    // MARK: - HeightAnchor equalTo

    func testHeightAnchorEqualTo() {

        let containerLayoutGuide = UILayoutGuide()

        scrollView.addLayoutGuide(containerLayoutGuide)

        containerLayoutGuide.layout.applyConstraint { guide in
            guide.heightAnchor(equalTo: scrollView.heightAnchor)
        }

        let constraints = self.scrollView.constraints

        XCTAssertEqual(constraints.count, 1, "Should have 1 constraint installed")
        XCTAssertEqual(constraints[0].firstAttribute, .height, "Should be height")
        XCTAssertEqual(constraints[0].relation, .equal, "Should be equal")
    }

    // MARK: - HeightAnchor greaterThanOrEqualTo

    func testHeightAnchorGreaterThanOrEqualTo() {

        let containerLayoutGuide = UILayoutGuide()
        scrollView.addLayoutGuide(containerLayoutGuide)

        containerLayoutGuide.layout.applyConstraint { guide in
            guide.heightAnchor(greaterThanOrEqualTo: scrollView.heightAnchor)
        }

        let constraints = self.scrollView.constraints

        XCTAssertEqual(constraints.count, 1, "Should have 1 constraint installed")
        XCTAssertEqual(constraints[0].firstAttribute, .height, "Should be height")
        XCTAssertEqual(constraints[0].relation, .greaterThanOrEqual, "Should be greaterThanOrEqual")
    }

    // MARK: - HeightAnchor lessThanOrEqualTo

    func testHeightAnchorLessThanOrEqualTo() {

        let containerLayoutGuide = UILayoutGuide()
        scrollView.addLayoutGuide(containerLayoutGuide)

        containerLayoutGuide.layout.applyConstraint { guide in
            guide.heightAnchor(lessThanOrEqualTo: scrollView.heightAnchor)
        }

        let constraints = self.scrollView.constraints

        XCTAssertEqual(constraints.count, 1, "Should have 1 constraint installed")
        XCTAssertEqual(constraints[0].firstAttribute, .height, "Should be height")
        XCTAssertEqual(constraints[0].relation, .lessThanOrEqual, "Should be lessThanOrEqual")
    }
}

#endif
