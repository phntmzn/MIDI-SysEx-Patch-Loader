

# MIDI SysEx Patch Loader

A SwiftUI application for loading, parsing, and managing SysEx patch files.

---

## Features

- Load SysEx patch files (.syx) from disk
- Parse raw SysEx data into individual messages
- Display and inspect patch contents
- Modular architecture: MIDI, Loader, Views

---

## Project Structure

```
MIDISysExLoader/
├── MIDI/
│   └── MIDIManager.swift        # Handles MIDI input/output
├── Loader/
│   └── PatchLoader.swift        # Loads and parses SysEx patch files
└── Views/
    └── LoaderView.swift         # SwiftUI interface to display and manage loaded patches
```

---

## Usage

### Load a Patch File
```swift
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
```

### SwiftUI View
```swift
LoaderView() // Visual interface for selecting and inspecting SysEx patch files
```

---

## Roadmap

- Support drag-and-drop for patch files
- Real-time sending of loaded patches to MIDI devices
- Batch loading and management of multiple patches

---

## License

MIT License

A modular SwiftUI app for loading and inspecting MIDI SysEx patch files.