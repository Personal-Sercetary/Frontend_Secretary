import SwiftUI

enum TaskType {
    case professional, personal
}

struct TaskItem: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
    let timeString: String
    let type: TaskType
    let duration: String?
    let priority: String?
}

extension TaskItem {
    static let mockTasks: [TaskItem] = [
        TaskItem(
            title: "Підготовка до дзвінка",
            subtitle: "Клієнт: Tech Solutions",
            timeString: "9:00 AM",
            type: .professional,
            duration: "1h duration",
            priority: nil
        ),
        TaskItem(
            title: "Відповісти клієнтам",
            subtitle: "Оновити статус проектів",
            timeString: "11:30 AM",
            type: .personal,
            duration: nil,
            priority: "High Priority"
        )
    ]
}
