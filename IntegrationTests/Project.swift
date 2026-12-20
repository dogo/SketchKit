import ProjectDescription

let project = Project(
    name: "SceneHost",
    packages: [.local(path: "..")],
    settings: .settings(base: ["SWIFT_VERSION": "6.0"]),
    targets: [
        .target(
            name: "SceneHost",
            destinations: [.iPad],
            product: .app,
            bundleId: "com.dogo.SketchKit.SceneHost",
            deploymentTargets: .iOS("17.0"),
            infoPlist: .extendingDefault(with: [
                "UILaunchScreen": [:],
                "UIApplicationSceneManifest": [
                    "UIApplicationSupportsMultipleScenes": true,
                    "UISceneConfigurations": [
                        "UIWindowSceneSessionRoleApplication": [[
                            "UISceneConfigurationName": "Test Scene",
                            "UISceneDelegateClassName": "$(PRODUCT_MODULE_NAME).SceneDelegate"
                        ]]
                    ]
                ]
            ]),
            sources: ["Host/**"]
        ),
        .target(
            name: "SceneHostTests",
            destinations: [.iPad],
            product: .unitTests,
            bundleId: "com.dogo.SketchKit.SceneHostTests",
            deploymentTargets: .iOS("17.0"),
            sources: ["Tests/**"],
            dependencies: [.target(name: "SceneHost"), .package(product: "SketchKit")]
        )
    ]
)
