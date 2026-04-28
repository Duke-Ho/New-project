import Foundation

struct GenerationRequest: Codable {
    let prompt: String
    let projectName: String?
    let agentProvider: String
}

struct GeneratedFile: Codable, Identifiable, Hashable {
    let path: String
    let content: String

    var id: String { path }
}

struct GenerationResponse: Codable {
    let jobId: String
    let status: String
    let projectName: String
    let summary: String
    let outputDirectory: String
    let previewCommand: String
    let files: [GeneratedFile]
}

struct HealthResponse: Codable {
    let status: String
    let service: String
}
