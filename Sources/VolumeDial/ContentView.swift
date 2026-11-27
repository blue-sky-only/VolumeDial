import Combine
import SwiftUI
import VolumeDialCore

/// 菜单栏弹出面板，提供当前音量显示、数字输入调节与校验提示
struct ContentView: View {
    @ObservedObject var controller: VolumeController

    @State private var inputText = ""
    @State private var errorMessage: String?
    @State private var successMessage: String?
    @State private var refreshTimer = Timer.publish(every: 0.5, on: .main, in: .common).autoconnect()

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("当前音量：\(controller.currentVolume)%")
                .font(.headline)

            HStack(spacing: 8) {
                TextField("输入 0-100", text: $inputText)
                    .textFieldStyle(.roundedBorder)
                    .frame(width: 130)
                    .onSubmit { applyVolume() }

                Button("调节") { applyVolume() }
            }

            if let error = errorMessage {
                Text(error)
                    .font(.caption)
                    .foregroundStyle(.red)
            }

            if let success = successMessage {
                Text(success)
                    .font(.caption)
                    .foregroundStyle(.green)
            }

            Divider()

            Button("退出") {
                NSApplication.shared.terminate(nil)
            }
        }
        .padding(16)
        .frame(width: 280)
        .onReceive(refreshTimer) { _ in
            controller.refreshVolume()
        }
    }

    /// 校验用户输入并调节音量
    private func applyVolume() {
        errorMessage = nil
        successMessage = nil

        switch VolumeValidator.validate(inputText) {
        case .failure(let message):
            errorMessage = message
        case .success(let value):
            if controller.setVolume(value) {
                successMessage = "已调节到 \(value)%"
                inputText = ""
            } else {
                errorMessage = "调节失败，请检查音频输出设备"
            }
        }
    }
}
