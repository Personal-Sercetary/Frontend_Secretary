import SwiftUI

enum Tab {
    case home, schedule, settings
}

struct BottomNavBar: View {
    @Binding var selectedTab: Tab

    var body: some View {
        HStack(spacing: 0) {
            TabBarIcon(
                iconName: "house",
                label: "Home",
                isSelected: selectedTab == .home
            ) { selectedTab = .home }

            Spacer()

            TabBarIcon(
                iconName: "calendar",
                selectedIconName: "calendar",
                label: "Schedule",
                isSelected: selectedTab == .schedule
            ) { selectedTab = .schedule }

            Spacer()

            TabBarIcon(
                iconName: "gearshape",
                label: "Settings",
                isSelected: selectedTab == .settings
            ) { selectedTab = .settings }
        }
        .padding(.horizontal, 40)
        .padding(.top, 12)
        .padding(.bottom, 20)
        .background(Color("bg-2"))
        .overlay(
            Rectangle()
                .frame(height: 0.5)
                .foregroundColor(Color(.separator)),
            alignment: .top
        )
    }
}

struct TabBarIcon: View {
    let iconName: String
    var selectedIconName: String? = nil
    let label: String
    let isSelected: Bool
    let action: () -> Void

    @State private var bouncing = false

    private var activeIcon: String {
        if let selected = selectedIconName {
            return isSelected ? selected : iconName
        }
        return isSelected ? iconName + ".fill" : iconName
    }

    var body: some View {
        Button(action: {
            action()
            withAnimation(.interpolatingSpring(stiffness: 300, damping: 10)) {
                bouncing = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                bouncing = false
            }
        }) {
            VStack(spacing: 4) {
                Image(systemName: activeIcon)
                    .font(.system(size: 22, weight: isSelected ? .semibold : .regular))
                    .foregroundColor(isSelected ? Color("tx-1") : Color("tx-3"))
                    .scaleEffect(bouncing ? 1.25 : 1.0)

                Text(label)
                    .font(.caption2)
                    .fontWeight(isSelected ? .semibold : .regular)
                    .foregroundColor(isSelected ? Color("tx-1") : Color("tx-3"))
            }
            .frame(width: 60)
        }
    }
}
