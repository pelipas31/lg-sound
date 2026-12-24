// NX_KEYDOWN is 0x0a. Releases are consumed by the tap but never count
// as a second turn. Held volume keys can repeat, mute cannot.
enum VolumeAction: Equatable {
    case adjust(Int), mute

    init?(data: Int) {
        guard (data >> 8) & 0xff == 0x0a else { return nil }
        switch (data >> 16) & 0xffff {
        case 0: self = .adjust(2)
        case 1: self = .adjust(-2)
        case 7 where data & 1 == 0: self = .mute
        default: return nil
        }
    }
}

// Main thread only. Accumulate turns in the UI value and keep at most
// one outstanding DDC write plus the latest absolute target.
struct VolumeWrites {
    private(set) var active = false
    private var next: Int?

    mutating func submit(_ target: Int) -> Int? {
        if active {
            next = target
            return nil
        }
        active = true
        return target
    }

    mutating func finish() -> Int? {
        defer { next = nil }
        active = next != nil
        return next
    }
}
