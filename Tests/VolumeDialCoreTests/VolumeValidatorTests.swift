import XCTest
@testable import VolumeDialCore

final class VolumeValidatorTests: XCTestCase {
    func testValidValues() {
        for value in [0, 1, 50, 99, 100] {
            let result = VolumeValidator.validate(String(value))
            guard case .success(let volume) = result else {
                return XCTFail("输入 \(value) 应当校验成功")
            }
            XCTAssertEqual(volume, value)
        }
    }

    func testEmptyInput() {
        let result = VolumeValidator.validate("   ")
        guard case .failure(let message) = result else {
            return XCTFail("空输入应当校验失败")
        }
        XCTAssertEqual(message, "请输入音量数值")
    }

    func testNonNumericInput() {
        let result = VolumeValidator.validate("abc")
        guard case .failure(let message) = result else {
            return XCTFail("非数字输入应当校验失败")
        }
        XCTAssertEqual(message, "请输入 0-100 之间的整数")
    }

    func testDecimalInput() {
        let result = VolumeValidator.validate("50.5")
        guard case .failure(let message) = result else {
            return XCTFail("小数输入应当校验失败")
        }
        XCTAssertEqual(message, "请输入 0-100 之间的整数")
    }

    func testOutOfRangeInput() {
        for text in ["-1", "101", "1000"] {
            let result = VolumeValidator.validate(text)
            guard case .failure(let message) = result else {
                return XCTFail("输入 \(text) 应当校验失败")
            }
            XCTAssertEqual(message, "音量需在 0-100 之间")
        }
    }
}
