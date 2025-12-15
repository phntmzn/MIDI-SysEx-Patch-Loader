

import Foundation
import CoreMIDI

/// MIDIManager
/// Handles MIDI input/output for the SysEx Patch Loader
final class MIDIManager {

    private var midiClient = MIDIClientRef()
    private var inputPort = MIDIPortRef()
    private var outputPort = MIDIPortRef()

    /// Callback for received MIDI notes
    var onNoteReceived: ((UInt8, UInt8, UInt8) -> Void)?

    /// List of available MIDI input sources
    var inputSources: [MIDIEndpointRef] {
        (0..<MIDIGetNumberOfSources()).map { MIDIGetSource($0) }
    }

    /// List of available MIDI destinations
    var outputDestinations: [MIDIEndpointRef] {
        (0..<MIDIGetNumberOfDestinations()).map { MIDIGetDestination($0) }
    }

    init(clientName: String = "MIDISysExPatchLoaderClient") {
        MIDIClientCreate(clientName as CFString, nil, nil, &midiClient)
        MIDIInputPortCreate(midiClient, "InputPort" as CFString, midiReadCallback, Unmanaged.passUnretained(self).toOpaque(), &inputPort)
        MIDIOutputPortCreate(midiClient, "OutputPort" as CFString, &outputPort)

        for source in inputSources {
            MIDIPortConnectSource(inputPort, source, nil)
        }
    }

    private let midiReadCallback: MIDIReadProc = { packetList, refCon, _ in
        guard let refCon else { return }
        let manager = Unmanaged<MIDIManager>.fromOpaque(refCon).takeUnretainedValue()
        var packet = packetList.pointee.packet

        for _ in 0..<packetList.pointee.numPackets {
            let note = packet.data.1
            let velocity = packet.data.2
            let channel = packet.data.0 & 0x0F

            manager.onNoteReceived?(note, velocity, channel)

            packet = MIDIPacketNext(&packet).pointee
        }
    }

    /// Send a MIDI note to a specific destination or the first available
    func sendNote(note: UInt8, velocity: UInt8, channel: UInt8 = 0, destination: MIDIEndpointRef? = nil) {
        var packet = MIDIPacket()
        packet.timeStamp = 0
        packet.length = 3
        packet.data.0 = 0x90 | channel
        packet.data.1 = note
        packet.data.2 = velocity

        var packetList = MIDIPacketList(numPackets: 1, packet: packet)
        let dest = destination ?? outputDestinations.first
        if let dest = dest {
            MIDISend(outputPort, dest, &packetList)
        }
    }
}

// Example usage
let midiManager = MIDIManager()
midiManager.onNoteReceived = { note, velocity, channel in
    print("Received note: \(note), velocity: \(velocity), channel: \(channel)")
}
print("Input Sources: \(midiManager.inputSources.count), Output Destinations: \(midiManager.outputDestinations.count)")