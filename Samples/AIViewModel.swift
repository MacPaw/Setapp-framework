import Combine
import Setapp
import SwiftUI

// MARK: - Message Model

struct ChatMessage: Identifiable, Equatable, Codable {
    let id: String
    let role: SetappAIAPI.Responses.Role
    let content: String
    let timestamp: Date

    init(id: String = UUID().uuidString, role: SetappAIAPI.Responses.Role, content: String, timestamp: Date = Date()) {
        self.id = id
        self.role = role
        self.content = content
        self.timestamp = timestamp
    }
}

// MARK: - Conversation State

struct ConversationState: Codable {
    var lastResponseId: String?
    var selectedModelId: String?

    init(lastResponseId: String? = nil, selectedModelId: String? = nil) {
        self.lastResponseId = lastResponseId
        self.selectedModelId = selectedModelId
    }
}

// MARK: - View Model

@Observable
@MainActor
class AIViewModel {
    #if os(iOS)
    var isActivated: Bool = false
    #endif

    // Models
    var availableModels: [SetappAIAPI.Model] = []
    var isLoadingModels = false
    var modelsError: Error?

    // Conversation state
    var state = ConversationState()
    var messages: [ChatMessage] = []
    var prompt: String = ""
    var isStreaming = false
    var streamingError: Error?

    // Decisions
    var decisionCommand = "rm -rf ~/Library/Caches/com.example.app"
    var isDeciding = false
    var decisionSummary: String?
    var decisionsError: Error?

    // Web Search
    var webSearchQuery = "launch agents on macOS"
    var webSearchModelID = "exa/exa"
    var isSearching = false
    var webSearchSummary: String?
    var webSearchError: Error?

    private var streamingTask: Task<Void, Never>?
    private var subscriptionCancellable: AnyCancellable?
    private var currentStreamingContent: String = ""

    private static let conversationStateKey = "AIViewModel.conversationState"

    init() {
        #if os(iOS)
        self.subscriptionCancellable = SetappManager.shared.publisher(for: \.subscription)
            .sink { [weak self] subscription in
                self?.isActivated = subscription?.isActive ?? false
            }
        #endif

        loadConversationState()
    }

    var selectedModel: SetappAIAPI.Model? {
        availableModels.first { $0.id == state.selectedModelId }
    }

    var canSendMessage: Bool {
        !isStreaming && !prompt.isEmpty && selectedModel != nil
    }

    // MARK: - Models API

    func loadModels() {
        isLoadingModels = true
        modelsError = nil

        Task {
            do {
                let models = try await SetappManager.shared.ai.models.list()
                self.availableModels = models
                if !self.webSearchModelIDs.contains(self.webSearchModelID), let firstID = self.webSearchModelIDs.first {
                    self.webSearchModelID = firstID
                }

                // Auto-select first model if none selected
                if self.state.selectedModelId == nil, let firstModel = models.first {
                    self.state.selectedModelId = firstModel.id
                    self.saveConversationState()
                }

                self.isLoadingModels = false
            } catch {
                self.modelsError = error
                self.isLoadingModels = false
            }
        }
    }

    // MARK: - Decisions API

    func decideCommand() {
        let command = decisionCommand
        guard !command.isEmpty, !isDeciding else { return }

        isDeciding = true
        decisionSummary = nil
        decisionsError = nil

        Task {
            do {
                let model: SetappAIAPI.Model = availableModels.first { $0.mode == .decisions } ?? "typesafe/jev-1.13"
                let response = try await SetappManager.shared.ai.decisions.create(
                    parameters: .init(
                        model: model,
                        state: .object(["tool": "shell", "command": command]),
                        questions: [
                            "safe_to_run": .noul(
                                instructions: "Is it safe to run this command without asking the user?",
                                ifTrue: "The command only reads data or removes files the app can recreate.",
                                ifFalse: "The command deletes user data, changes system settings or reaches the network."
                            ),
                            "risk": .choice(options: [
                                "low": "Read-only or easily undone.",
                                "medium": "Changes files the app owns.",
                                "high": "Deletes user data or changes the system."
                            ])
                        ]
                    ),
                    timeoutInterval: 30
                )
                self.decisionSummary = Self.summary(of: response, command: command)
            } catch {
                self.decisionsError = error
            }
            self.isDeciding = false
        }
    }

    private static func summary(of response: SetappAIAPI.Decisions.DecisionsResponse, command: String) -> String {
        let answers = response.answers.sorted { $0.key < $1.key }.map { name, answer in
            switch answer {
            case let .noul(noul):
                let verdict = noul.probability >= 0.8 ? "run it" : "ask the user"
                return "\(name): yes with \(percent(noul.probability)), so \(verdict)"
            case let .choice(choice):
                let confidence = choice.confidence.map { ", confidence \(percent($0))" } ?? ""
                return "\(name): \(choice.choice)\(confidence)"
            case let .score(score):
                return "\(name): \(score.score)"
            case .refusal:
                return "\(name): the model declined to answer"
            case let .unsupported(object):
                return "\(name): unsupported answer type \(object.type.rawValue)"
            }
        }
        return (["Command: \(command)"] + answers +
            ["Model: \(response.model), input tokens: \(response.usage.inputTokens)"])
            .joined(separator: "\n")
    }

    private static func percent(_ value: Double) -> String {
        "\(Int((value * 100).rounded()))%"
    }

    // MARK: - Web Search API

    var webSearchModelIDs: [String] {
        let ids = availableModels.filter { $0.mode == .webSearch }.map(\.id)
        return ids.isEmpty ? ["exa/exa", "brave/brave"] : ids
    }

    func searchWeb() {
        let query = webSearchQuery
        guard !query.isEmpty, !isSearching else { return }

        isSearching = true
        webSearchSummary = nil
        webSearchError = nil

        let model = SetappAIAPI.Model(id: webSearchModelID, mode: .webSearch, capabilities: [])
        Task {
            do {
                let response = try await SetappManager.shared.ai.webSearch.search(
                    parameters: .init(model: model, query: query, limit: 5),
                    timeoutInterval: 30
                )
                self.webSearchSummary = Self.summary(of: response, query: query)
            } catch {
                self.webSearchError = error
            }
            self.isSearching = false
        }
    }

    /// Each provider answers in its own shape: Exa puts the results in `results`, Brave in `web.results`.
    private static func summary(of response: SetappAIAPI.WebSearch.WebSearchResponse, query: String) -> String {
        let web = response.json["web"] as? [String: any Sendable]
        let results = response.json["results"] as? [[String: any Sendable]]
            ?? web?["results"] as? [[String: any Sendable]]
            ?? []
        let lines = results.enumerated().map { index, result in
            let title = result["title"] as? String ?? "Untitled"
            let url = result["url"] as? String ?? ""
            return "\(index + 1). \(title)\n   \(url)"
        }
        let found = lines.isEmpty ? ["Nothing found"] : lines
        return (["Query: \(query)"] + found).joined(separator: "\n")
    }

    // MARK: - Conversation Management

    func clearConversation() {
        state = ConversationState(selectedModelId: state.selectedModelId)
        prompt = ""
        streamingError = nil
        messages = []
        saveConversationState()
    }

    // MARK: - Persistence

    private func saveConversationState() {
        if let encoded = try? JSONEncoder().encode(state) {
            UserDefaults.standard.set(encoded, forKey: Self.conversationStateKey)
        }
    }

    private func loadConversationState() {
        guard let data = UserDefaults.standard.data(forKey: Self.conversationStateKey),
              let decoded = try? JSONDecoder().decode(ConversationState.self, from: data)
        else {
            return
        }
        state = decoded
    }

    // MARK: - Streaming API

    func sendMessage() {
        guard let model = selectedModel, !prompt.isEmpty else { return }

        // Cancel any existing stream
        cancelStreaming()

        // Add user message
        let userMessage = ChatMessage(role: .user, content: prompt)
        messages.append(userMessage)

        // Clear prompt
        let messageContent = prompt
        prompt = ""

        isStreaming = true
        streamingError = nil
        currentStreamingContent = ""

        streamingTask = Task {
            do {
                let stream = try await SetappManager.shared.ai.responses.createStream(
                    model: model,
                    input: [.message(messageContent)],
                    previousResponseID: self.state.lastResponseId, // Use for keeping conversation context
                    include: [.messageOutputTextLogprobs],
                    store: true,
                    temperature: 0.5,
                    streamOptions: .init(includeObfuscation: false)
                )

                let assistantMessageId = UUID().uuidString
                let assistantMessage = ChatMessage(id: assistantMessageId, role: .assistant, content: "")
                self.messages.append(assistantMessage)

                // Process streaming events
                for try await event in stream {
                    guard !Task.isCancelled else {
                        self.updateLastMessage(content: self.currentStreamingContent + "\n\n⚠️ Stream cancelled")
                        break
                    }

                    // Handle text deltas
                    if case let .response(.outputText(.delta(delta))) = event {
                        self.currentStreamingContent += delta.delta
                        self.updateLastMessage(content: self.currentStreamingContent)
                    }

                    if case let .response(.responseLifecycle(.completed(lifecycleEvent))) = event {
                        state.lastResponseId = lifecycleEvent.response.id
                    }
                }

                if !Task.isCancelled {
                    // Finalize message
                    self.updateLastMessage(content: self.currentStreamingContent)
                }

                self.currentStreamingContent = ""
                self.isStreaming = false
                self.saveConversationState()

            } catch is CancellationError {
                self.updateLastMessage(content: self.currentStreamingContent + "\n\n⚠️ Stream cancelled")
                self.currentStreamingContent = ""
                self.isStreaming = false
                self.saveConversationState()
            } catch {
                self.streamingError = error
                self
                    .updateLastMessage(content: self
                        .currentStreamingContent + "\n\n❌ Error: \(error.localizedDescription)")
                self.currentStreamingContent = ""
                self.isStreaming = false
                self.saveConversationState()
            }
        }
    }

    func cancelStreaming() {
        streamingTask?.cancel()
        streamingTask = nil
    }

    private func updateLastMessage(content: String) {
        guard let lastIndex = messages.indices.last else { return }
        let lastMessage = messages[lastIndex]
        messages[lastIndex] = ChatMessage(
            id: lastMessage.id,
            role: lastMessage.role,
            content: content,
            timestamp: lastMessage.timestamp
        )
    }
}
