import Foundation

struct ChatMessage: Identifiable, Equatable {
    let id = UUID()
    let role: Role
    let text: String
    let time: Date
    var isTyping: Bool = false

    enum Role { case assistant, user }
}
