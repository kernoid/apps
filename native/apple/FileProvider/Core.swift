// SPDX-License-Identifier: MIT
import Foundation
import KernoidProviderCore

/// What the core answered instead: its message, and whether the login has ended or expired.
struct CoreError: Error {
  let message: String
  let unauthorized: Bool
}

/// The core of the file shells (rust/src/provider.rs) as Swift sees it: a request as a dictionary, the answer's `ok`
/// as one, its `error` thrown – with the login handled here.
///
/// The system may run the extension of each domain (one per store) in a process of its own, and all of them share one
/// login and one store of vaults. So that no process ever renews with a refresh token another one has already used, a
/// session is opened under a lock in the app group's container – between processes – and the core never renews in the
/// background (`renew: false`): a process opens again with the newest login in the keychain when it differs from the
/// one it opened with, or when a call answers `unauthorized` (the access token expired), and keeps what the core gives
/// back before letting go.
///
/// `call` holds that lock until it is answered; `transfer`, for content on its way, only while it takes the session –
/// a large file would hold up every store otherwise.
final class Core {
  static let shared = Core()

  /// A session of the core, closed there when nobody uses it any more – a transfer may outlast the session's turn.
  private final class Session {
    let id: UInt64
    init(_ id: UInt64) { self.id = id }
    deinit { _ = try? Core.raw(["op": "close", "session": id]) }
  }

  private let inProcess = NSLock()
  private var session: Session?
  /// The kept login this process opened with or last stored.
  private var seen: String?

  private init() {}

  /// Calls `op` with `arguments` in a session of the shell's login, one call after another – between processes too.
  func call(_ op: String, _ arguments: [String: Any] = [:]) throws -> [String: Any] {
    try locked {
      let used = try current()
      do {
        return try ask(op, arguments, in: used)
      } catch let error as CoreError where error.unauthorized {
        // Expired, or ended: once more with the newest login; a login that ended answers `unauthorized` again.
        session = nil
        return try ask(op, arguments, in: current())
      }
    }
  }

  /// As `call`, for `op`s that carry content: others go on meanwhile. Not for what lies in a vault on a space – its
  /// store on the device is written by one process at a time, so that goes through `call`.
  func transfer(_ op: String, _ arguments: [String: Any]) throws -> [String: Any] {
    let used = try locked { try current() }
    do {
      return try ask(op, arguments, in: used)
    } catch let error as CoreError where error.unauthorized {
      let next = try locked {
        // Another call may have opened again already.
        if session === used { session = nil }
        return try current()
      }
      return try ask(op, arguments, in: next)
    }
  }

  private func locked<T>(_ body: () throws -> T) throws -> T {
    inProcess.lock()
    defer { inProcess.unlock() }
    let lock = try FileLock()
    defer { lock.release() }
    return try body()
  }

  /// The session with the newest kept login, opened when there is none. Only under the lock.
  private func current() throws -> Session {
    guard let stored = try SharedLogin.read() else {
      session = nil
      throw CoreError(message: "The file manager has no login for kernoid.", unauthorized: true)
    }
    if let session, stored == seen { return session }
    session = nil
    // Opening renews the login, and it is the only thing that does.
    let opened = try Core.raw(["op": "open", "kept": stored, "renew": false])
    guard let id = (opened["session"] as? NSNumber)?.uint64Value else {
      throw CoreError(message: "The core opened no session.", unauthorized: false)
    }
    let next = Session(id)
    let kept = opened["kept"] as? String ?? stored
    if kept != stored { try SharedLogin.write(kept) }
    seen = kept
    session = next
    return next
  }

  private func ask(_ op: String, _ arguments: [String: Any], in session: Session) throws -> [String: Any] {
    var request = arguments
    request["op"] = op
    request["session"] = session.id
    return try withExtendedLifetime(session) { try Core.raw(request) }
  }

  /// One request through the C boundary.
  static func raw(_ request: [String: Any]) throws -> [String: Any] {
    let data = try JSONSerialization.data(withJSONObject: request)
    guard let text = String(data: data, encoding: .utf8) else {
      throw CoreError(message: "A request that is not text.", unauthorized: false)
    }
    guard let answer = text.withCString({ kernoid_provider_call($0) }) else {
      throw CoreError(message: "The core gave no answer.", unauthorized: false)
    }
    defer { kernoid_provider_free(answer) }
    let parsed = try JSONSerialization.jsonObject(with: Data(String(cString: answer).utf8)) as? [String: Any]
    if let ok = parsed?["ok"] as? [String: Any] { return ok }
    let error = parsed?["error"] as? [String: Any]
    throw CoreError(
      message: error?["message"] as? String ?? "The core's answer is unreadable.",
      unauthorized: error?["unauthorized"] as? Bool ?? false)
  }
}

/// An exclusive lock on a file in the app group's container, held across processes until released (`flock`). Without
/// an app group – an unsigned build – the lock is taken in the temporary directory, which only this process sees.
private struct FileLock {
  private let descriptor: Int32

  init() throws {
    let directory =
      FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: SharedLogin.appGroup)
      ?? FileManager.default.temporaryDirectory
    let path = directory.appendingPathComponent("fileprovider.lock").path
    descriptor = open(path, O_CREAT | O_RDWR | O_CLOEXEC, 0o600)
    guard descriptor >= 0 else {
      throw CoreError(message: "The lock file cannot be opened (\(errno)).", unauthorized: false)
    }
    while flock(descriptor, LOCK_EX) != 0 {
      guard errno == EINTR else {
        close(descriptor)
        throw CoreError(message: "The lock cannot be taken (\(errno)).", unauthorized: false)
      }
    }
  }

  func release() {
    flock(descriptor, LOCK_UN)
    close(descriptor)
  }
}
