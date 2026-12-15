import Foundation
import Combine
import SwiftUI

@MainActor
final class AIChatViewModel: ObservableObject {

    // MARK: - Published State

    @Published var messages: [ChatMessage] = []
    @Published var messageText: String = ""
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil

    // MARK: - Computed

    var canSend: Bool {
        !messageText.trimmingCharacters(in: .whitespaces).isEmpty && !isLoading
    }

    // MARK: - Init

    init() {
        messages = [
            ChatMessage(
                role: .assistant,
                text: "Hello. I'm your Serene Productivity assistant. How can I help you find clarity and focus today?",
                time: Date()
            )
        ]
    }

    // MARK: - Actions

    func sendMessage() {
        let trimmed = messageText.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty, !isLoading else { return }

        appendMessage(ChatMessage(role: .user, text: trimmed, time: Date()))
        messageText = ""
        isLoading = true

        Task {
            await fetchAIResponse(for: trimmed)
        }
    }

    func clearError() {
        errorMessage = nil
    }

    // MARK: - Private

    private func fetchAIResponse(for userText: String) async {
        // Show typing indicator
        let typingMessage = ChatMessage(role: .assistant, text: "", time: Date(), isTyping: true)
        appendMessage(typingMessage)

        do {
            // Підготовка повідомлень для API (без typing-індикатора)
            let apiMessages = messages
                .filter { !$0.isTyping }
                .map { ["role": $0.role == .user ? "user" : "assistant",
                        "content": $0.text] }

            let response = try await AIService.shared.sendMessage(messages: apiMessages)

            removeTypingIndicator()
            appendMessage(ChatMessage(role: .assistant, text: response, time: Date()))

        } catch {
            removeTypingIndicator()
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }

    private func appendMessage(_ message: ChatMessage) {
        withAnimation(.spring(response: 0.3)) {
            messages.append(message)
        }
    }

    private func removeTypingIndicator() {
        withAnimation(.spring(response: 0.3)) {
            messages.removeAll { $0.isTyping }
        }
    }
}
