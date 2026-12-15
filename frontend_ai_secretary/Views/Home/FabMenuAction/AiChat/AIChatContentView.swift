import SwiftUI

struct AIChatContentView: View {
    @StateObject private var viewModel = AIChatViewModel()
    @FocusState private var isInputFocused: Bool
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            headerView
            Divider().background(Color("tx-3").opacity(0.2))
            messagesView
            inputBar
            disclaimerView
        }
        .background(Color("bg-1"))
        .alert("Error", isPresented: Binding(
            get: { viewModel.errorMessage != nil },
            set: { if !$0 { viewModel.clearError() } }
        )) {
            Button("OK") { viewModel.clearError() }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
    }

    // MARK: - Subviews

    private var headerView: some View {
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
                        .fill(viewModel.isLoading ? Color.orange : Color.green)
                        .frame(width: 7, height: 7)
                    Text(viewModel.isLoading ? "Thinking..." : "Online")
                        .font(.system(size: 13))
                        .foregroundColor(Color("tx-2"))
                        .animation(.easeInOut, value: viewModel.isLoading)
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
    }

    private var messagesView: some View {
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

                    ForEach(viewModel.messages) { msg in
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
            .scrollDismissesKeyboard(.interactively)
            .onChange(of: viewModel.messages.count) { _ in
                withAnimation(.easeOut(duration: 0.3)) {
                    proxy.scrollTo("bottom", anchor: .bottom)
                }
            }
            .onAppear {
                proxy.scrollTo("bottom", anchor: .bottom)
            }
        }
    }

    private var inputBar: some View {
        HStack(alignment: .center, spacing: 0) {
            Button(action: {}) {
                Image(systemName: "plus.circle")
                    .font(.system(size: 22))
                    .foregroundColor(Color("tx-3"))
                    .frame(width: 44, height: 44)
            }

            TextField("Ask AI Assistant...", text: $viewModel.messageText, axis: .vertical)
                .font(.system(size: 15))
                .foregroundColor(Color("tx-1"))
                .lineLimit(1...5)
                .focused($isInputFocused)
                .frame(maxWidth: .infinity)
                .onSubmit { viewModel.sendMessage() }

            Button(action: {
                isInputFocused = false
                viewModel.sendMessage()
            }) {
                ZStack {
                    Circle()
                        .fill(viewModel.canSend ? Color("accent") : Color("bg-2"))
                        .frame(width: 36, height: 36)
                    Image(systemName: viewModel.canSend ? "arrow.up" : "mic.fill")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(viewModel.canSend ? .white : Color("tx-3"))
                }
            }
            .disabled(!viewModel.canSend && !viewModel.messageText.isEmpty)
            .animation(.spring(response: 0.2), value: viewModel.canSend)
            .padding(.trailing, 4)
        }
        .padding(.vertical, 6)
        .background(Color("bg-2"))
        .cornerRadius(30)
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
    }

    private var disclaimerView: some View {
        Text("AI Assistant can make mistakes. Consider verifying important information.")
            .font(.system(size: 11))
            .foregroundColor(Color("tx-3"))
            .multilineTextAlignment(.center)
            .padding(.horizontal, 20)
            .padding(.bottom, 16)
    }
}
