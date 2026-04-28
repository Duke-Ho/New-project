import Foundation
import Observation

@MainActor
@Observable
final class AppModel {
    var backendURL = "http://127.0.0.1:8000"
    var projectName = "idea-lab"
    var agentProvider = "stub"
    var prompt = """
Build a small web app for freelancers to track projects, invoices, and client notes.
"""
    var isSubmitting = false
    var healthStatus = "Not checked"
    var result: GenerationResponse?
    var errorMessage: String?
    var activityLog: [String] = [
        "Ready to send a coding prompt to the backend."
    ]

    private let apiClient = GenerationAPIClient()

    func checkBackendHealth() async {
        activityLog.append("Checking backend health at \(backendURL)")

        do {
            let response = try await apiClient.checkHealth(baseURL: backendURL)
            healthStatus = "\(response.status) (\(response.service))"
            activityLog.append("Backend is healthy.")
        } catch {
            healthStatus = "Unavailable"
            errorMessage = error.localizedDescription
            activityLog.append("Health check failed: \(error.localizedDescription)")
        }
    }

    func submitPrompt() async {
        guard !prompt.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            errorMessage = "Enter a prompt before generating a project."
            return
        }

        isSubmitting = true
        errorMessage = nil
        result = nil
        activityLog.append("Submitting prompt for project generation.")

        let request = GenerationRequest(
            prompt: prompt,
            projectName: projectName.isEmpty ? nil : projectName,
            agentProvider: agentProvider
        )

        do {
            let response = try await apiClient.generate(request: request, baseURL: backendURL)
            result = response
            activityLog.append("Generated \(response.files.count) files at \(response.outputDirectory)")
        } catch {
            errorMessage = error.localizedDescription
            activityLog.append("Generation failed: \(error.localizedDescription)")
        }

        isSubmitting = false
    }
}
