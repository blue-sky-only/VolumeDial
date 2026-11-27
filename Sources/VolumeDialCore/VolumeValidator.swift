import Foundation

/// 音量输入校验结果
public enum VolumeValidationResult {
    case success(Int)
    case failure(String)
}

/// 音量输入校验器，把用户输入的文本转换为 0-100 的整数
public enum VolumeValidator {
    /// 校验输入文本，成功返回音量值，失败返回中文提示
    public static func validate(_ text: String) -> VolumeValidationResult {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !trimmed.isEmpty else {
            return .failure("请输入音量数值")
        }

        guard let value = Int(trimmed), String(value) == trimmed else {
            return .failure("请输入 0-100 之间的整数")
        }

        guard (0...100).contains(value) else {
            return .failure("音量需在 0-100 之间")
        }

        return .success(value)
    }
}
