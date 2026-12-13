import Foundation
import Testing

/// `.githooks/pre-push` with the Swift tools replaced by stubs that record how they were called.
@Suite("The pre-push hook")
struct MathPrePushHookTests {
    private static let root = URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
    private static let zero = String(repeating: "0", count: 40)
    private static let one = String(repeating: "1", count: 40)

    /// The calls the hook makes for these input lines, one line for each call.
    private static func calls(input: String, flags: [String: String] = [:]) throws -> [String] {
        let manager = FileManager.default
        let temporary = ProcessInfo.processInfo.environment["TMPDIR"] ?? manager.temporaryDirectory.path
        let work = URL(fileURLWithPath: temporary).appendingPathComponent("pre-push-\(UUID().uuidString)")
        try manager.createDirectory(at: work, withIntermediateDirectories: true)
        defer { try? manager.removeItem(at: work) }

        let record = work.appendingPathComponent("calls")
        try Data().write(to: record)
        for tool in ["swift", "swiftformat", "swiftlint"] {
            let stub = work.appendingPathComponent(tool)
            try "#!/bin/sh\necho \"\(tool) $*\" >> \"\(record.path)\"\n".write(to: stub, atomically: true, encoding: .utf8)
            try manager.setAttributes([.posixPermissions: 0o755], ofItemAtPath: stub.path)
        }

        var environment = ProcessInfo.processInfo.environment
        for name in ["SWIFT_ARGS", "SWIFTFORMAT_ARGS", "SWIFTLINT_ARGS"] {
            environment[name] = flags[name]
        }
        environment["PATH"] = work.path + ":" + (environment["PATH"] ?? "/usr/bin:/bin")

        let hook = Process()
        hook.executableURL = URL(fileURLWithPath: "/usr/bin/env")
        hook.arguments = ["bash", root.appendingPathComponent(".githooks/pre-push").path]
        hook.currentDirectoryURL = root
        hook.environment = environment
        let lines = Pipe()
        hook.standardInput = lines
        hook.standardOutput = FileHandle.nullDevice
        hook.standardError = FileHandle.nullDevice
        try hook.run()
        try lines.fileHandleForWriting.write(contentsOf: Data(input.utf8))
        try lines.fileHandleForWriting.close()
        hook.waitUntilExit()

        return try String(contentsOf: record, encoding: .utf8).split(separator: "\n").map(String.init)
    }

    @Test("a push that only deletes a branch runs no gate")
    func deleteOnly() throws {
        let calls = try Self.calls(input: "(delete) \(Self.zero) refs/heads/a \(Self.one)\n")
        #expect(calls.isEmpty)
    }

    @Test("a push that carries a commit runs the gates, with or without a delete beside it")
    func carriesACommit() throws {
        let input = "(delete) \(Self.zero) refs/heads/a \(Self.one)\nrefs/heads/b \(Self.one) refs/heads/b \(Self.zero)\n"
        #expect(try Self.calls(input: input).contains("swift test"))
    }

    @Test("the flags of the environment reach the build and the test")
    func flags() throws {
        let calls = try Self.calls(
            input: "refs/heads/b \(Self.one) refs/heads/b \(Self.zero)\n",
            flags: ["SWIFT_ARGS": "--cache-path /x/cache"],
        )
        #expect(calls.contains("swift build --cache-path /x/cache"))
        #expect(calls.contains("swift test --cache-path /x/cache"))
    }

    @Test("run by hand, with no lines, the gates run")
    func byHand() throws {
        #expect(try Self.calls(input: "").contains("swift build"))
    }
}
