import SwiftUI

struct SignIn: View {
    @ObservedObject var viewModel: AuthViewModel
    @State private var isPasswordVisible: Bool = false
    @State private var email = ""
    @State private var password = ""
    @State private var stayLoggedIn = false
    
    var body: some View {
        ZStack {
            Color("bg-1").ignoresSafeArea()
            
            VStack {
                VStack(alignment: .leading, spacing: 15) {
                    Text("Welcome")
                        .foregroundColor(Color("tx-1"))
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    Text("Continue your journey with rooted warmth. Please enter your details below.")
                        .font(.subheadline)
                        .foregroundColor(Color("tx-2"))
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                
                Spacer()
                
                VStack(spacing: 35) {
                        VStack(alignment: .leading, spacing: 15) {
                          
                            CustomInputField(
                                title: "Email address",
                                iconName: "envelope",
                                placeholder: "Enter your email address",
                                text: $email,
                                keyboardType: .emailAddress,
                                textContentType: .emailAddress
                            )
                            
                            CustomInputField(
                                title: "Password",
                                iconName: "lock",
                                placeholder: "Enter your password",
                                text: $password,
                                isPassword: true,
                                textContentType: .password
                            )
                            
                        }
                    
                    HStack {
                        Toggle("", isOn: $stayLoggedIn)
                            .toggleStyle(SwitchToggleStyle(tint: .accentColor))
                            .labelsHidden()
                        
                        Text("Stay logged in")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        
                        Spacer()
                        
                        Button("Forgot Password?") {}
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    
                    if let errorMessage = viewModel.errorMessage {
                        Text(errorMessage)
                            .foregroundColor(.red)
                            .font(.caption)
                    }
                    
                    if viewModel.isLoading {
                        ProgressView().padding()
                    } else {
                        Button("Login") {
                            Task { await viewModel.signIn(email: email, password: password) }
                        }
                        .buttonStyle(PrimaryButtonStyle())
                    }
                }
                
                Spacer()
                
                VStack(spacing: 35) {
                    HStack {
                        Rectangle().frame(height: 0.5).foregroundColor(Color(.separator))
                        Text("Or continue with...").font(.caption).foregroundColor(.secondary)
                        Rectangle().frame(height: 0.5).foregroundColor(Color(.separator))
                    }
                    
                    SocialSignInButton(text: "Google") {
                        await viewModel.signInWithGoogle()
                    }
                    .disabled(viewModel.isLoading)
                }
                
                Spacer()
                
                HStack {
                    Text("Don't have an account?")
                        .foregroundColor(.secondary)
                    NavigationLink(destination: SignUp(viewModel: viewModel)) {
                        Text("Sign up")
                            .fontWeight(.bold)
                            .foregroundColor(Color("tx-1"))
                    }
                }
                .font(.subheadline)
                
            }
            .padding(.horizontal,24)
            .padding(.vertical,60)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color("bg-2"))
            .cornerRadius(35)
            .overlay(
                RoundedRectangle(cornerRadius: 35)
                    .stroke(Color(.separator), lineWidth: 2)
            )
            .padding(16) 
            .onTapGesture {
                hideKeyboard()            }
        }
        .navigationBarHidden(true)
    }
}

