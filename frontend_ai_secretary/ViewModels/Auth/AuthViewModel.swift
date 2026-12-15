import Foundation
import Supabase
import SwiftUI
import Combine
import GoogleSignIn

@MainActor
class AuthViewModel: ObservableObject {
    @Published var isAuthenticated = false
    @Published var isLoading = false
    @Published var errorMessage: String? = nil
    
    init() {
        Task {
            await checkSession()
        }
    }
    
    func checkSession() async {
        do {
            let _ = try await SupabaseManager.client.auth.session
            self.isAuthenticated = true
        } catch {
            self.isAuthenticated = false
        }
    }
    
    func signIn(email: String, password: String) async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        
        do {
            try await SupabaseManager.client.auth.signIn(email: email, password: password)
            print(" SignUp response: ")
            isAuthenticated = true
        } catch {
            errorMessage = error.localizedDescription 
        }
    }
     
    func signUp(email: String, password: String) async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            let response = try await SupabaseManager.client.auth.signUp(
                email: email,
                password: password
            )
            print(" SignUp response: \(response)")
            isAuthenticated = true
        } catch {
            print(" SignUp error: \(error)")
            errorMessage = error.localizedDescription
        }
    }

    func signInWithGoogle() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let rootViewController = windowScene.windows.first?.rootViewController else {
            errorMessage = "Не вдалось знайти вікно"
            return
        }
        
        do {
            let result = try await GIDSignIn.sharedInstance.signIn(
                withPresenting: rootViewController
            )
            
            guard let idToken = result.user.idToken?.tokenString else {
                errorMessage = "Не вдалось отримати токен"
                return
            }
            try await SupabaseManager.client.auth.signInWithIdToken(
                credentials: .init(
                    provider: .google,
                    idToken: idToken,
                    accessToken: result.user.accessToken.tokenString
                )
            )
            
            isAuthenticated = true
            
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    func signOut() async {
            isLoading = true
            errorMessage = nil
            defer { isLoading = false }
            
            do {
                try await SupabaseManager.client.auth.signOut()
                GIDSignIn.sharedInstance.signOut()
                isAuthenticated = false
                print(" Користувач успішно вийшов")
            } catch {
                errorMessage = error.localizedDescription
                print(" Помилка виходу: \(error)")
            }
        }
}

