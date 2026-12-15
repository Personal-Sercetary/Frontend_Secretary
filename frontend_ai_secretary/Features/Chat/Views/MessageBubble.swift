import SwiftUI

struct MessageBubble: View {
    let message: ChatMessage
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
                VStack(alignment: isUser ? .trailing : .leading, spacing: 4) {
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

                    Text(message.time, style: .time)
                        .font(.system(size: 10))
                        .foregroundColor(Color("tx-3"))
                        .padding(.horizontal, 4)
                }
            }

            if !isUser { Spacer(minLength: 60) }
        }
    }
}
