import Foundation
import Synchronization

/// A custom console sink receiving a method name and a formatted message.
public typealias ConsoleFunction = @Sendable (_ method: String, _ message: String) -> Void

private let consoleFunctionState = Mutex<ConsoleFunction?>(nil)
private let warnedOnceState = Mutex<Set<String>>([])

/// Installs a custom console function used by `log`, `warn`, `error`, and `warnOnce`.
///
/// ```js
/// THREE.setConsoleFunction( ( method, message, ...params ) => { ... } );
/// ```
///
/// ```swift
/// setConsoleFunction { method, message in
///     print("[\(method)] \(message)")
/// }
/// ```
public func setConsoleFunction(_ function: ConsoleFunction?) {
    consoleFunctionState.withLock { $0 = function }
}

/// Returns the custom console function, if one is installed.
public func getConsoleFunction() -> ConsoleFunction? {
    consoleFunctionState.withLock { $0 }
}

private func emitConsole(_ method: String, _ parts: [String]) {
    let message = parts.joined(separator: " ")
    if let handler = getConsoleFunction() {
        handler(method, message)
        return
    }
    switch method {
    case "error":
        FileHandle.standardError.write(Data((message + "\n").utf8))
    default:
        print(message)
    }
}

/// Writes a log message through the configured console function.
public func log(_ parts: String...) {
    emitConsole("log", parts)
}

/// Writes a warning through the configured console function.
public func warn(_ parts: String...) {
    emitConsole("warn", parts)
}

/// Writes an error through the configured console function.
public func error(_ parts: String...) {
    emitConsole("error", parts)
}

/// Writes a warning once per unique message.
public func warnOnce(_ parts: String...) {
    let message = parts.joined(separator: " ")
    let inserted = warnedOnceState.withLock { $0.insert(message).inserted }
    if inserted {
        emitConsole("warn", [message])
    }
}
