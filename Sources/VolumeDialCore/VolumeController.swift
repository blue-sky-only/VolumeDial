import AudioToolbox
import Combine
import CoreAudio
import Foundation

/// 系统音量控制器，基于 CoreAudio 读写默认输出设备的音量
@MainActor
public final class VolumeController: ObservableObject {
    /// 当前系统音量百分比（0-100）
    @Published public var currentVolume: Int = 0

    public init() {
        currentVolume = readVolume()
    }

    /// 从系统重新读取音量并刷新显示，覆盖键盘快捷键调节等外部变化
    public func refreshVolume() {
        let volume = readVolume()
        if volume != currentVolume {
            currentVolume = volume
        }
    }

    /// 设置系统音量百分比，超出范围的值会被截断到 0-100
    @discardableResult
    public func setVolume(_ value: Int) -> Bool {
        let clamped = min(100, max(0, value))
        let scalar = Float32(clamped) / 100.0
        let device = defaultOutputDevice
        guard device != 0 else { return false }

        if setProperty(
            selector: kAudioHardwareServiceDeviceProperty_VirtualMainVolume,
            device: device,
            scalar: scalar
        ) {
            currentVolume = clamped
            return true
        }

        // 部分设备不支持虚拟主音量，回退到主声道音量
        if setProperty(
            selector: kAudioDevicePropertyVolumeScalar,
            element: kAudioObjectPropertyElementMain,
            device: device,
            scalar: scalar
        ) {
            currentVolume = clamped
            return true
        }

        return false
    }

    /// 读取当前系统音量百分比
    public func readVolume() -> Int {
        let device = defaultOutputDevice
        guard device != 0 else { return 0 }

        if let scalar = readProperty(
            selector: kAudioHardwareServiceDeviceProperty_VirtualMainVolume,
            device: device
        ) {
            return Int((scalar * 100).rounded())
        }

        if let scalar = readProperty(
            selector: kAudioDevicePropertyVolumeScalar,
            element: kAudioObjectPropertyElementMain,
            device: device
        ) {
            return Int((scalar * 100).rounded())
        }

        return 0
    }

    // MARK: - CoreAudio 底层封装

    /// 获取系统默认输出设备
    private var defaultOutputDevice: AudioDeviceID {
        var address = AudioObjectPropertyAddress(
            mSelector: kAudioHardwarePropertyDefaultOutputDevice,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )
        var deviceID = AudioDeviceID(0)
        var size = UInt32(MemoryLayout<AudioDeviceID>.size)
        let status = AudioObjectGetPropertyData(
            AudioObjectID(kAudioObjectSystemObject),
            &address,
            0,
            nil,
            &size,
            &deviceID
        )
        return status == noErr ? deviceID : 0
    }

    /// 读取设备上的音量标量（0.0-1.0）
    private func readProperty(
        selector: AudioObjectPropertySelector,
        element: AudioObjectPropertyElement = kAudioObjectPropertyElementMain,
        device: AudioDeviceID
    ) -> Float32? {
        var address = AudioObjectPropertyAddress(
            mSelector: selector,
            mScope: kAudioObjectPropertyScopeOutput,
            mElement: element
        )
        var scalar: Float32 = 0
        var size = UInt32(MemoryLayout<Float32>.size)
        let status = AudioObjectGetPropertyData(device, &address, 0, nil, &size, &scalar)
        return status == noErr ? scalar : nil
    }

    /// 写入设备上的音量标量（0.0-1.0）
    private func setProperty(
        selector: AudioObjectPropertySelector,
        element: AudioObjectPropertyElement = kAudioObjectPropertyElementMain,
        device: AudioDeviceID,
        scalar: Float32
    ) -> Bool {
        var address = AudioObjectPropertyAddress(
            mSelector: selector,
            mScope: kAudioObjectPropertyScopeOutput,
            mElement: element
        )
        var value = scalar
        let size = UInt32(MemoryLayout<Float32>.size)
        let status = AudioObjectSetPropertyData(device, &address, 0, nil, size, &value)
        return status == noErr
    }
}
