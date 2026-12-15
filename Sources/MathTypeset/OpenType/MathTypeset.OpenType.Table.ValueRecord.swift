import Foundation

public extension MathTypeset.OpenType.Table {
    struct ValueRecord: Equatable, Sendable {
        public var value: Int16
        public var deviceOffset: UInt16

        public init(value: Int16, deviceOffset: UInt16) {
            self.value = value
            self.deviceOffset = deviceOffset
        }
    }
}
