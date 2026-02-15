// Package.swift
// Swift Package wrapping the seekable offline smart‑speed podcast engine

// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "SmartSpeedKit",
    platforms: [
        .iOS(.v15),
        .macOS(.v12)
    ],
    products: [
        .library(
            name: "SmartSpeedKit",
            targets: ["SmartSpeedKit"]
        )
    ],
    targets: [
        .target(
            name: "SmartSpeedKit"
        ),
        .testTarget(
            name: "SmartSpeedKitTests",
            dependencies: ["SmartSpeedKit"]
        )
    ]
)