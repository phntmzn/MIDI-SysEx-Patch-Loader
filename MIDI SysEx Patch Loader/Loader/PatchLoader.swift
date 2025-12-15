

import Foundation

/// PatchLoader
/// Loads and parses SysEx patch files
final class PatchLoader {

    /// Load a SysEx file from a given URL
    func loadFile(url: URL) throws -> [[UInt8]] {
        let data = try Data(contentsOf: url)
        return parseSysExData(Array(data))
    }

    /// Parse raw SysEx data into individual messages
    private func parseSysExData(_ data: [UInt8]) -> [[UInt8]] {
        var messages: [[UInt8]] = []
        var buffer: [UInt8] = []
        var isInMessage = false

        for byte in data {
            if byte == 0xF0 {
                buffer = [byte]
                isInMessage = true
            } else if isInMessage {
                buffer.append(byte)
                if byte == 0xF7 {
                    messages.append(buffer)
                    buffer = []
                    isInMessage = false
                }
            }
        }

        return messages
    }
}

// Example usage
let loader = PatchLoader()
if let url = URL(string: "file:///path/to/patch.syx") {
    do {
        let patches = try loader.loadFile(url: url)
        for patch in patches {
            print("Loaded SysEx patch: \(patch.map { String(format: \"0x%02X\", $0) }.joined(separator: \" \"))")
        }
    } catch {
        print("Error loading patch: \(error)")
    }
}