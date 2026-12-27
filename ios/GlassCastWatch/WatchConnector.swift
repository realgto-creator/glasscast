import Foundation
import WatchConnectivity

/// Sends capture / record requests to the iPhone app over `WCSession` and shows
/// what the phone replies. The recording state shown here always comes from the
/// phone's reply, never from guessing on the watch.
final class WatchConnector: NSObject, ObservableObject, WCSessionDelegate {
  @Published var statusText = ""
  @Published var isRecording = false

  override init() {
    super.init()
    guard WCSession.isSupported() else { return }
    let session = WCSession.default
    session.delegate = self
    session.activate()
  }

  func capture() {
    send(["action": "capture"])
  }

  func toggleRecord() {
    send(["action": "record"])
  }

  private func send(_ message: [String: Any]) {
    guard WCSession.isSupported(), WCSession.default.isReachable else {
      statusText = "未連線"
      return
    }
    WCSession.default.sendMessage(message, replyHandler: { [weak self] reply in
      DispatchQueue.main.async {
        guard let self else { return }
        switch reply["state"] as? String {
        case "captured":
          self.statusText = "已拍"
        case "recording":
          self.isRecording = true
          self.statusText = "錄影中"
        case "idle":
          self.isRecording = false
          self.statusText = "已停錄"
        default:
          break
        }
      }
    }, errorHandler: { [weak self] _ in
      DispatchQueue.main.async { self?.statusText = "未連線" }
    })
  }

  // MARK: - WCSessionDelegate

  func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {}
}
