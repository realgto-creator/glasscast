import Foundation
import WatchConnectivity

/// Bridges the Apple Watch companion app to the manager. The watch sends
/// `["action": "capture"]` / `["action": "record"]` with `sendMessage`; the bridge
/// hands them to the closures the manager installs (same pattern as `MJPEGServer`'s
/// `onCaptureRequest` / `onRecordRequest`) and replies with the manager's state.
/// `WearablesManager` is not an `NSObject`, so the `WCSessionDelegate` conformance
/// lives here instead.
final class WatchBridge: NSObject, WCSessionDelegate {
  /// Called on the main queue when the watch asks for a photo.
  var onCapture: (() -> Void)?
  /// Called on the main queue when the watch asks to toggle recording.
  var onRecordRequest: (() -> Void)?
  /// The state reported back to the watch after a record toggle: "recording" or "idle".
  var stateProvider: (() -> String)?

  override init() {
    super.init()
    guard WCSession.isSupported() else { return }
    let session = WCSession.default
    session.delegate = self
    session.activate()
  }

  // MARK: - WCSessionDelegate

  func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {}

  func sessionDidBecomeInactive(_ session: WCSession) {}

  func sessionDidDeactivate(_ session: WCSession) {
    // Reactivate so a swapped watch keeps working.
    session.activate()
  }

  func session(_ session: WCSession, didReceiveMessage message: [String: Any], replyHandler: @escaping ([String: Any]) -> Void) {
    let action = message["action"] as? String
    DispatchQueue.main.async { [weak self] in
      guard let self else {
        replyHandler(["state": "unavailable"])
        return
      }
      switch action {
      case "capture":
        onCapture?()
        replyHandler(["state": "captured"])
      case "record":
        onRecordRequest?()
        replyHandler(["state": stateProvider?() ?? "idle"])
      default:
        replyHandler(["state": "unknown"])
      }
    }
  }
}
