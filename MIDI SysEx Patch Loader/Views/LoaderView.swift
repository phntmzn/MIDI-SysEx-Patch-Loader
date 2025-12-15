import SwiftUI

struct LoaderView: View {

    @State private var patchFiles: [URL] = []
    @State private var selectedPatch: URL?
    private let patchLoader = PatchLoader()

    var body: some View {
        VStack(spacing: 20) {
            Text("SysEx Patch Loader")
                .font(.largeTitle)
                .bold()
                .padding()

            Button("Select Patch Files") {
                let panel = NSOpenPanel()
                panel.allowedFileTypes = ["syx"]
                panel.allowsMultipleSelection = true
                if panel.runModal() == .OK {
                    patchFiles = panel.urls
                }
            }
            .padding()
            .background(Color.blue)
            .foregroundColor(.white)
            .cornerRadius(8)

            List(patchFiles, id: \ .self, selection: $selectedPatch) { url in
                Text(url.lastPathComponent)
            }
            .frame(height: 200)

            if let selected = selectedPatch {
                VStack(alignment: .leading) {
                    Text("Selected Patch: \(selected.lastPathComponent)")
                        .font(.headline)

                    let patches = try? patchLoader.loadFile(url: selected)
                    if let patches = patches {
                        List(patches.indices, id: \ .self) { index in
                            Text("Patch \(index + 1): \(patches[index].map { String(format: \"0x%02X\", $0) }.joined(separator: " "))")
                        }
                        .frame(height: 200)
                    } else {
                        Text("Failed to load patch.")
                    }
                }
                .padding()
            }

            Spacer()
        }
        .padding()
    }
}

struct LoaderView_Previews: PreviewProvider {
    static var previews: some View {
        LoaderView()
    }
}
