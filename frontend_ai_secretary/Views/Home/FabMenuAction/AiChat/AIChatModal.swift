import SwiftUI

struct AIChatSheetView: View {
    @Binding var isPresented: Bool

    var body: some View {
        AIChatContentView()
            .presentationDetents([.large])
            .presentationDragIndicator(.visible)
            .presentationCornerRadius(24)
    }
}
