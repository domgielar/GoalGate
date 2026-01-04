import Foundation

let project = Project(
    name: "GoalGate",
    organizationName: "GoalGate",
    packages: [],
    settings: Settings(base: ["DEVELOPMENT_TEAM": "": "",
        "CODE_SIGN_IDENTITY": "Apple Development",
        "CODE_SIGN_STYLE": "Automatic",
        "MARKETING_VERSION": "1.0",
        "CURRENT_PROJECT_VERSION": "1"
    ]),
    targets: [
        Target(
            name: "GoalGate",
            platform: .iOS,
            product: .app,
            bundleId: "com.domgielar.goalgate",
            deploymentTarget: "17.0",
            infoPlist: [
                "UILaunchScreen": [:],
                "UIApplicationSceneManifest": [
                    "UIApplicationSupportsMultipleScenes": true
                ]
            ],
            sources: ["**/*.swift"],
            resources: [],
            dependencies: []
        )
    ]
)
