import SwiftUI

struct ContentView: View {
  @StateObject private var connector = WatchConnector()

  var body: some View {
    VStack(spacing: 8) {
      Button {
        connector.capture()
      } label: {
        Text("拍照")
          .font(.title3.bold())
          .frame(maxWidth: .infinity)
          .padding(.vertical, 4)
      }
      .buttonStyle(.borderedProminent)

      Button {
        connector.toggleRecord()
      } label: {
        Text(connector.isRecording ? "停錄" : "錄影")
          .font(.title3.bold())
          .frame(maxWidth: .infinity)
          .padding(.vertical, 4)
      }
      .buttonStyle(.borderedProminent)
      .tint(connector.isRecording ? .red : .gray)

      if !connector.statusText.isEmpty {
        Text(connector.statusText)
          .font(.footnote)
          .foregroundStyle(.secondary)
      }
    }
    .padding(.horizontal, 4)
  }
}
