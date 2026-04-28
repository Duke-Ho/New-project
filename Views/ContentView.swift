import SwiftUI

struct ContentView: View {
    @Bindable var model: AppModel

    var body: some View {
        NavigationSplitView {
            sidebar
        } detail: {
            detail
        }
        .navigationSplitViewStyle(.balanced)
        .toolbar {
            ToolbarItemGroup {
                Button("Check Health") {
                    Task {
                        await model.checkBackendHealth()
                    }
                }

                Button(model.isSubmitting ? "Generating..." : "Generate Web App") {
                    Task {
                        await model.submitPrompt()
                    }
                }
                .buttonStyle(.borderedProminent)
                .disabled(model.isSubmitting)
            }
        }
        .alert("Request Failed", isPresented: alertIsPresented, actions: {
            Button("OK") {
                model.errorMessage = nil
            }
        }, message: {
            Text(model.errorMessage ?? "")
        })
    }

    private var sidebar: some View {
        List {
            Section("Pipeline") {
                LabeledContent("Backend", value: model.backendURL)
                LabeledContent("Agent", value: model.agentProvider)
                LabeledContent("Health", value: model.healthStatus)
            }

            Section("Generated Files") {
                if let result = model.result {
                    ForEach(result.files) { file in
                        VStack(alignment: .leading, spacing: 2) {
                            Text(file.path)
                                .lineLimit(1)
                            Text(String(file.content.prefix(72)) + (file.content.count > 72 ? "..." : ""))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .lineLimit(2)
                        }
                        .padding(.vertical, 2)
                    }
                } else {
                    Text("No generated files yet")
                        .foregroundStyle(.secondary)
                }
            }
        }
        .listStyle(.sidebar)
    }

    private var detail: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                promptCard
                resultCard
                logCard
            }
            .padding(24)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var promptCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Idea Intake")
                .font(.title2.weight(.semibold))

            Text("Describe the app you want the coding agent to build.")
                .foregroundStyle(.secondary)

            TextField("Project name", text: $model.projectName)

            TextField("Backend URL", text: $model.backendURL)

            Picker("Agent Provider", selection: $model.agentProvider) {
                Text("Stub").tag("stub")
                Text("OpenAI").tag("openai")
                Text("Anthropic").tag("anthropic")
            }
            .pickerStyle(.segmented)

            TextEditor(text: $model.prompt)
                .font(.body.monospaced())
                .frame(minHeight: 220)

            HStack {
                Button("Generate Web App") {
                    Task {
                        await model.submitPrompt()
                    }
                }
                .buttonStyle(.borderedProminent)
                .disabled(model.isSubmitting)

                if model.isSubmitting {
                    ProgressView()
                        .controlSize(.small)
                }
            }
        }
        .padding(20)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
    }

    private var resultCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Generation Result")
                .font(.title3.weight(.semibold))

            if let result = model.result {
                LabeledContent("Job ID", value: result.jobId)
                LabeledContent("Status", value: result.status)
                LabeledContent("Project", value: result.projectName)
                LabeledContent("Output", value: result.outputDirectory)
                LabeledContent("Preview", value: result.previewCommand)
                Text(result.summary)
                    .foregroundStyle(.secondary)
            } else {
                Text("Submit a prompt to generate a starter web app.")
                    .foregroundStyle(.secondary)
            }
        }
        .padding(20)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
    }

    private var logCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Activity")
                .font(.title3.weight(.semibold))

            ForEach(Array(model.activityLog.enumerated()), id: \.offset) { _, entry in
                Text(entry)
                    .font(.callout.monospaced())
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding(20)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
    }

    private var alertIsPresented: Binding<Bool> {
        Binding(
            get: { model.errorMessage != nil },
            set: { isPresented in
                if !isPresented {
                    model.errorMessage = nil
                }
            }
        )
    }
}
