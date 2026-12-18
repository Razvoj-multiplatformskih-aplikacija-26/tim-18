// swift-tools-version: 5.9

import PackageDescription

let package = Package(
  name: "marshal_location",
  platforms: [.iOS("13.0")],
  products: [.library(name: "marshal-location", targets: ["marshal_location"])],
  dependencies: [.package(name: "FlutterFramework", path: "../FlutterFramework")],
  targets: [
    .target(
      name: "marshal_location",
      dependencies: [.product(name: "FlutterFramework", package: "FlutterFramework")]
    )
  ]
)
