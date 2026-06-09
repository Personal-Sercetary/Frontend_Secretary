import SwiftUI

// MARK: - New Task Modal

struct NewTaskModalView: View {
    @Binding var isPresented: Bool
    @State private var taskName: String = ""
    @State private var selectedCategory: TaskCategory = .professional
    @State private var selectedDate: Date = Date()
    @State private var selectedTime: Date = Calendar.current.date(bySettingHour: 9, minute: 0, second: 0, of: Date()) ?? Date()
    @State private var selectedDuration: TaskDuration = .oneHour
    @State private var notes: String = ""
    @State private var showDatePicker: Bool = false
    @State private var showTimePicker: Bool = false

    enum TaskCategory { case professional, personal }
    enum TaskDuration: String, CaseIterable {
        case thirtyMin = "30 min"
        case oneHour = "1 hour"
        case twoHours = "2 hours"
        case threeHours = "3 hours"
    }

    private var dateFormatter: DateFormatter {
        let f = DateFormatter()
        f.dateFormat = "MMMM d"
        return f
    }
    private var timeFormatter: DateFormatter {
        let f = DateFormatter()
        f.dateFormat = "HH:mm"
        return f
    }

    var body: some View {
        ZStack {
            // Dimmed background
            Color.black.opacity(0.3)
                .ignoresSafeArea()
                .onTapGesture { dismiss() }

            VStack(spacing: 0) {
                Spacer()

                VStack(spacing: 0) {
                    // Drag handle
                    Capsule()
                        .fill(Color("tx-3").opacity(0.4))
                        .frame(width: 36, height: 4)
                        .padding(.top, 12)
                        .padding(.bottom, 20)

                    ScrollView(showsIndicators: false) {
                        VStack(alignment: .leading, spacing: 24) {

                            // Title
                            Text("New Task")
                                .font(.system(size: 26, weight: .bold))
                                .foregroundColor(Color("tx-1"))
                                .padding(.horizontal, 20)

                            // Task Name
                            VStack(alignment: .leading, spacing: 8) {
                                Label("Task Name", systemImage: "")
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundColor(Color("tx-2"))
                                    .padding(.horizontal, 20)

                                TextField("E.g., Review project brief...", text: $taskName)
                                    .font(.system(size: 16))
                                    .foregroundColor(Color("tx-1"))
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 14)
                                    .background(Color("bg-2"))
                                    .cornerRadius(12)
                                    .padding(.horizontal, 20)
                            }

                            // Category
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Category")
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundColor(Color("tx-2"))
                                    .padding(.horizontal, 20)

                                HStack(spacing: 0) {
                                    categoryButton(.professional, label: "Professional")
                                    categoryButton(.personal, label: "Personal")
                                }
                                .background(Color("bg-2"))
                                .cornerRadius(12)
                                .padding(.horizontal, 20)
                            }

                            // Date
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Date")
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundColor(Color("tx-2"))
                                    .padding(.horizontal, 20)

                                Button(action: { withAnimation { showDatePicker.toggle(); showTimePicker = false } }) {
                                    HStack(spacing: 10) {
                                        Image(systemName: "calendar")
                                            .foregroundColor(Color("tx-2"))
                                        Text(isToday(selectedDate) ? "Today, \(dateFormatter.string(from: selectedDate))" : dateFormatter.string(from: selectedDate))
                                            .font(.system(size: 16))
                                            .foregroundColor(Color("tx-1"))
                                        Spacer()
                                        Image(systemName: "chevron.down")
                                            .font(.system(size: 12))
                                            .foregroundColor(Color("tx-3"))
                                            .rotationEffect(.degrees(showDatePicker ? 180 : 0))
                                    }
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 14)
                                    .background(Color("bg-2"))
                                    .cornerRadius(12)
                                }
                                .padding(.horizontal, 20)

                                if showDatePicker {
                                    DatePicker("", selection: $selectedDate, displayedComponents: .date)
                                        .datePickerStyle(.graphical)
                                        .tint(Color("accent"))
                                        .padding(.horizontal, 20)
                                        .transition(.opacity.combined(with: .move(edge: .top)))
                                }
                            }

                            // Time & Duration
                            HStack(alignment: .top, spacing: 12) {
                                // Time
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Time")
                                        .font(.system(size: 13, weight: .medium))
                                        .foregroundColor(Color("tx-2"))

                                    Button(action: { withAnimation { showTimePicker.toggle(); showDatePicker = false } }) {
                                        HStack(spacing: 8) {
                                            Image(systemName: "clock")
                                                .foregroundColor(Color("tx-2"))
                                                .font(.system(size: 14))
                                            Text(timeFormatter.string(from: selectedTime))
                                                .font(.system(size: 16))
                                                .foregroundColor(Color("tx-1"))
                                            Spacer()
                                        }
                                        .padding(.horizontal, 14)
                                        .padding(.vertical, 14)
                                        .background(Color("bg-2"))
                                        .cornerRadius(12)
                                    }
                                }

                                // Duration
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Duration")
                                        .font(.system(size: 13, weight: .medium))
                                        .foregroundColor(Color("tx-2"))

                                    Menu {
                                        ForEach(TaskDuration.allCases, id: \.self) { d in
                                            Button(d.rawValue) { selectedDuration = d }
                                        }
                                    } label: {
                                        HStack(spacing: 8) {
                                            Image(systemName: "hourglass")
                                                .foregroundColor(Color("tx-2"))
                                                .font(.system(size: 14))
                                            Text(selectedDuration.rawValue)
                                                .font(.system(size: 16))
                                                .foregroundColor(Color("tx-1"))
                                            Spacer()
                                            Image(systemName: "chevron.down")
                                                .font(.system(size: 12))
                                                .foregroundColor(Color("tx-3"))
                                        }
                                        .padding(.horizontal, 14)
                                        .padding(.vertical, 14)
                                        .background(Color("bg-2"))
                                        .cornerRadius(12)
                                    }
                                }
                            }
                            .padding(.horizontal, 20)

                            if showTimePicker {
                                DatePicker("", selection: $selectedTime, displayedComponents: .hourAndMinute)
                                    .datePickerStyle(.wheel)
                                    .labelsHidden()
                                    .tint(Color("accent"))
                                    .frame(maxWidth: .infinity)
                                    .padding(.horizontal, 20)
                                    .transition(.opacity.combined(with: .move(edge: .top)))
                            }

                            // Notes
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Notes (Optional)")
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundColor(Color("tx-2"))
                                    .padding(.horizontal, 20)

                                ZStack(alignment: .topLeading) {
                                    if notes.isEmpty {
                                        Text("Add details or reminders...")
                                            .font(.system(size: 16))
                                            .foregroundColor(Color("tx-3"))
                                            .padding(.horizontal, 16)
                                            .padding(.top, 14)
                                    }
                                    TextEditor(text: $notes)
                                        .font(.system(size: 16))
                                        .foregroundColor(Color("tx-1"))
                                        .scrollContentBackground(.hidden)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 10)
                                        .frame(minHeight: 100)
                                }
                                .background(Color("bg-2"))
                                .cornerRadius(12)
                                .padding(.horizontal, 20)
                            }

                            // Action Buttons
                            HStack(spacing: 12) {
                                Button(action: dismiss) {
                                    Text("Cancel")
                                        .font(.system(size: 16, weight: .medium))
                                        .foregroundColor(Color("tx-2"))
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 16)
                                        .background(Color("bg-2"))
                                        .cornerRadius(14)
                                }

                                Button(action: createTask) {
                                    HStack(spacing: 6) {
                                        Text("Create Task")
                                            .font(.system(size: 16, weight: .semibold))
                                        Image(systemName: "plus")
                                            .font(.system(size: 14, weight: .semibold))
                                    }
                                    .foregroundColor(Color("bg-1"))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 16)
                                    .background(Color("accent"))
                                    .cornerRadius(14)
                                }
                            }
                            .padding(.horizontal, 20)
                            .padding(.bottom, 36)
                        }
                        .padding(.bottom, 8)
                    }
                }
                .background(Color("bg-1"))
                .cornerRadius(24, corners: [.topLeft, .topRight])
            }
        }
        .ignoresSafeArea(edges: .bottom)
        .transition(
            .asymmetric(
                insertion: .move(edge: .bottom).combined(with: .opacity),
                removal: .move(edge: .bottom).combined(with: .opacity)
            )
        )
    }

    @ViewBuilder
    private func categoryButton(_ cat: TaskCategory, label: String) -> some View {
        Button(action: { withAnimation(.spring(response: 0.25)) { selectedCategory = cat } }) {
            Text(label)
                .font(.system(size: 15, weight: selectedCategory == cat ? .semibold : .regular))
                .foregroundColor(selectedCategory == cat ? Color("bg-1") : Color("tx-2"))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(
                    selectedCategory == cat
                        ? Color("accent")
                        : Color.clear
                )
                .cornerRadius(10)
                .padding(4)
        }
    }

    private func isToday(_ date: Date) -> Bool {
        Calendar.current.isDateInToday(date)
    }

    private func dismiss() {
        withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
            isPresented = false
        }
    }

    private func createTask() {
        // Handle task creation here
        dismiss()
    }
}
