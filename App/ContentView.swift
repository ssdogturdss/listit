import SwiftUI

struct ContentView: View {
    @State private var selectedFileURL: URL?
    @State private var listItems: [String] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var isFileImporterPresented = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Text("ListIt")
                    .font(.largeTitle)
                    .fontWeight(.bold)

                Text("Upload any file to turn into a list")
                    .font(.title3)
                    .multilineTextAlignment(.center)

                Button(action: {
                    isFileImporterPresented = true
                }) {
                    Text("Upload File")
                        .font(.title2)
                        .frame(minWidth: 200, minHeight: 48)
                }
                .buttonStyle(.borderedProminent)
                .disabled(isLoading)

                if isLoading {
                    ProgressView("Processing...")
                        .font(.title3)
                }

                if let error = errorMessage {
                    Text(error)
                        .font(.title3)
                        .foregroundStyle(.red)
                    Button("Retry") {
                        errorMessage = nil
                        if let url = selectedFileURL {
                            uploadFile(url)
                        }
                    }
                    .font(.title3)
                    .frame(minHeight: 48)
                }

                if !listItems.isEmpty {
                    Text("Your List")
                        .font(.title2)
                        .fontWeight(.semibold)
                    List(listItems, id: \.self) { item in
                        Text(item)
                            .font(.title2)
                            .padding(.vertical, 8)
                    }
                    .frame(maxHeight: 400)
                } else if !isLoading && errorMessage == nil {
                    Text("No list yet. Upload a file.")
                        .font(.title3)
                        .foregroundStyle(.secondary)
                    Text("List resets on close (no storage key)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    // Phase 1: real .fileImporter -> multipart upload -> list states wired per contract
                }

                Spacer()
            }
            .padding()
            .navigationTitle("ListIt")
            .fileImporter(
                isPresented: $isFileImporterPresented,
                allowedContentTypes: [.item],
                allowsMultipleSelection: false
            ) { result in
                switch result {
                case .success(let urls):
                    if let url = urls.first {
                        selectedFileURL = url
                        uploadFile(url)
                    }
                case .failure(let error):
                    errorMessage = error.localizedDescription
                }
            }
        }
    }

    private func uploadFile(_ url: URL) {
        isLoading = true
        errorMessage = nil
        listItems = []

        guard url.startAccessingSecurityScopedResource() else {
            errorMessage = "Cannot access file"
            isLoading = false
            return
        }
        defer { url.stopAccessingSecurityScopedResource() }

        let apiURL = URL(string: "http://localhost:3000/api/process")!
        var request = URLRequest(url: apiURL)
        request.httpMethod = "POST"

        let boundary = UUID().uuidString
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")

        var data = Data()
        data.append("--\(boundary)\r\n".data(using: .utf8)!)
        data.append("Content-Disposition: form-data; name=\"upload\"; filename=\"\(url.lastPathComponent)\"\r\n".data(using: .utf8)!)
        data.append("Content-Type: application/octet-stream\r\n\r\n".data(using: .utf8)!)
        if let fileData = try? Data(contentsOf: url) {
            data.append(fileData)
        }
        data.append("\r\n--\(boundary)--\r\n".data(using: .utf8)!)

        request.httpBody = data

        URLSession.shared.dataTask(with: request) { responseData, _, error in
            DispatchQueue.main.async {
                isLoading = false
                if let error = error {
                    errorMessage = error.localizedDescription
                    return
                }
                guard let responseData = responseData,
                      let json = try? JSONDecoder().decode([String: [String]].self, from: responseData),
                      let list = json["list"] else {
                    errorMessage = "Invalid response"
                    return
                }
                listItems = list
            }
        }.resume()
    }
}

struct SecondView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "heart.fill")
                .font(.system(size: 48))
                .foregroundStyle(.red)
            Text("Second screen")
                .font(.largeTitle)
                .fontWeight(.bold)
            Text("NavigationLink brought you here. Add more screens as new Swift files in the App folder.")
                .font(.title3)
                .multilineTextAlignment(.center)
            Spacer()
        }
        .padding()
        .navigationTitle("Second")
    }
}

#Preview {
    ContentView()
}
