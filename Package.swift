// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "PaperPlaneMaster",
    platforms: [.iOS(.v16)],
    products: [
        .executable(name: "PaperPlaneMaster", targets: ["PaperPlaneMaster"])
    ],
    targets: [
        .executableTarget(
            name: "PaperPlaneMaster",
            path: "PaperPlaneMaster",
            exclude: ["Info.plist"],
            resources: [
                .process("Info.plist")
            ]
        )
    ]
)
