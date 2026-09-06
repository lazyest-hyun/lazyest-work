#!/usr/bin/env swift
import Foundation
let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
let process = Process()
process.executableURL = URL(fileURLWithPath: "/usr/bin/env")
process.arguments = ["swift", root.appendingPathComponent("scripts/generate-brand-icon.swift").path, "work", root.appendingPathComponent("macos/LazyestWork/Assets/AppIcon.iconset").path]
try process.run(); process.waitUntilExit(); exit(process.terminationStatus)
