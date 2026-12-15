import SwiftUI

struct AuthView: View {
    @StateObject private var viewModel = AuthViewModel()
    
    var body: some View {
        Group {
            if viewModel.isAuthenticated {
                MainTabView()
            } else {
                NavigationStack {
                    SignIn(viewModel: viewModel)
                }
            }
        }
    }
}

#Preview {
    AuthView()
}
