import SwiftUI

// MARK: - Sheet wrapper (використовується через .sheet)

struct AIChatSheetView: View {
    @Binding var isPresented: Bool

    var body: some View {
        AIChatContentView()
            .presentationDetents([.large])
            .presentationDragIndicator(.visible)
            .presentationCornerRadius(24)
    }
}

// MARK: - Основний контент чату

struct AIChatContentView: View {
    @State private var messageText: String = ""
    @State private var messages: [ChatMessage] = ChatMessage.mockMessages
    @FocusState private var isInputFocused: Bool
    @Environment(\.dismiss) private var dismiss

    struct ChatMessage: Identifiable, Equatable {
        let id = UUID()
        let role: Role
        let text: String
        let time: Date
        var isTyping: Bool = false

        enum Role { case assistant, user }

        static let mockMessages: [ChatMessage] = [
            ChatMessage(
                role: .assistant,
                text: "Hello. I'm your Serene Productivity assistant. How can I help you find clarity and focus today?",
                time: Date()
            )
        ]
    }

    var body: some View {
        VStack(spacing: 0) {

            // Header
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(Color("accent").opacity(0.15))
                        .frame(width: 44, height: 44)
                    Image(systemName: "leaf.fill")
                        .font(.system(size: 18))
                        .foregroundColor(Color("accent"))
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text("AI Assistant")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(Color("tx-1"))
                    HStack(spacing: 5) {
                        Circle()
                            .fill(Color.green)
                            .frame(width: 7, height: 7)
                        Text("Online")
                            .font(.system(size: 13))
                            .foregroundColor(Color("tx-2"))
                    }
                }

                Spacer()

                Button(action: { dismiss() }) {
                    Image(systemName: "xmark")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(Color("tx-2"))
                        .frame(width: 32, height: 32)
                        .background(Color("bg-2"))
                        .clipShape(Circle())
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)
            .padding(.bottom, 12)

            Divider()
                .background(Color("tx-3").opacity(0.2))

            // Messages
            ScrollViewReader { proxy in
                ScrollView(showsIndicators: false) {
                    LazyVStack(spacing: 12) {
                        Text("Today")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(Color("tx-3"))
                            .padding(.horizontal, 14)
                            .padding(.vertical, 6)
                            .background(Color("bg-2"))
                            .cornerRadius(20)
                            .padding(.top, 16)

                        ForEach(messages) { msg in
                            MessageBubble(message: msg)
                                .id(msg.id)
                                .transition(.asymmetric(
                                    insertion: .move(edge: msg.role == .user ? .trailing : .leading)
                                        .combined(with: .opacity),
                                    removal: .opacity
                                ))
                        }

                        Color.clear.frame(height: 1).id("bottom")
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 8)
                }
                .onChange(of: messages.count) { _ in
                    withAnimation(.easeOut(duration: 0.3)) {
                        proxy.scrollTo("bottom", anchor: .bottom)
                    }
                }
                .onAppear {
                    proxy.scrollTo("bottom", anchor: .bottom)
                }
            }

            // Input Bar
            HStack(alignment: .center, spacing: 0) {
                // Plus button
                Button(action: {}) {
                    Image(systemName: "plus.circle")
                        .font(.system(size: 22))
                        .foregroundColor(Color("tx-3"))
                        .frame(width: 44, height: 44)
                }

                // Text field
                TextField("Ask AI Assistant...", text: $messageText, axis: .vertical)
                    .font(.system(size: 15))
                    .foregroundColor(Color("tx-1"))
                    .lineLimit(1...5)
                    .focused($isInputFocused)
                    .frame(maxWidth: .infinity)

                // Mic / Send button
                Button(action: messageText.trimmingCharacters(in: .whitespaces).isEmpty ? {} : sendMessage) {
                    ZStack {
                        Circle()
                            .fill(Color("accent"))
                            .frame(width: 36, height: 36)
                        Image(systemName: messageText.trimmingCharacters(in: .whitespaces).isEmpty
                              ? "mic.fill" : "arrow.up")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(.white)
                    }
                }
                .animation(.spring(response: 0.2), value: messageText.isEmpty)
                .padding(.trailing, 4)
            }
            .padding(.vertical, 6)
            .background(Color("bg-2"))
            .cornerRadius(30)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)

            // Disclaimer
            Text("AI Assistant can make mistakes. Consider verifying important information.")
                .font(.system(size: 11))
                .foregroundColor(Color("tx-3"))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 20)
                .padding(.bottom, 16)
        }
        .background(Color("bg-1"))
    }

    // MARK: - Send

    private func sendMessage() {
        let trimmed = messageText.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }

        withAnimation(.spring(response: 0.3)) {
            messages.append(ChatMessage(role: .user, text: trimmed, time: Date()))
        }
        messageText = ""

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            withAnimation(.spring(response: 0.3)) {
                messages.append(ChatMessage(role: .assistant, text: "...", time: Date(), isTyping: true))
            }
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) {
            withAnimation(.spring(response: 0.3)) {
                messages.removeAll { $0.isTyping }
                messages.append(ChatMessage(
                    role: .assistant,
                    text: "I'm analysing your request. Give me a moment to check your schedule…",
                    time: Date()
                ))
            }
        }
    }
}

// MARK: - Message Bubble

private struct MessageBubble: View {
    let message: AIChatContentView.ChatMessage
    var isUser: Bool { message.role == .user }

    var body: some View {
        HStack(alignment: .bottom, spacing: 8) {
            if isUser { Spacer(minLength: 60) }

            if !isUser {
                ZStack {
                    Circle()
                        .fill(Color("accent").opacity(0.15))
                        .frame(width: 28, height: 28)
                    Image(systemName: "leaf.fill")
                        .font(.system(size: 11))
                        .foregroundColor(Color("accent"))
                }
            }

            if message.isTyping {
                TypingIndicator()
                    .padding(.horizontal, 14)
                    .padding(.vertical, 12)
                    .background(Color("bg-2"))
                    .cornerRadius(18, corners: [.topLeft, .topRight, .bottomRight])
            } else {
                Text(message.text)
                    .font(.system(size: 15))
                    .foregroundColor(isUser ? .white : Color("tx-1"))
                    .padding(.horizontal, 14)
                    .padding(.vertical, 11)
                    .background(isUser ? Color("accent") : Color("bg-2"))
                    .cornerRadius(18, corners: isUser
                        ? [.topLeft, .topRight, .bottomLeft]
                        : [.topLeft, .topRight, .bottomRight]
                    )
            }

            if !isUser { Spacer(minLength: 60) }
        }
    }
}

// MARK: - Typing Indicator

private struct TypingIndicator: View {
    @State private var animating = false

    var body: some View {
        HStack(spacing: 4) {
            ForEach(0..<3, id: \.self) { i in
                Circle()
                    .fill(Color("tx-3"))
                    .frame(width: 7, height: 7)
                    .scaleEffect(animating ? 1.3 : 0.8)
                    .animation(
                        .easeInOut(duration: 0.5)
                        .repeatForever()
                        .delay(Double(i) * 0.18),
                        value: animating
                    )
            }
        }
        .onAppear { animating = true }
    }
}

// MARK: - Helpers

extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
}

struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners
    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}
