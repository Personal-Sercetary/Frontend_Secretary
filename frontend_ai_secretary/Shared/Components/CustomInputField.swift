import SwiftUI

struct CustomInputField: View {
   
    let title: String
    let iconName: String
    let placeholder: String
    @Binding var text: String
    var isPassword: Bool = false
    var keyboardType: UIKeyboardType = .default
    var textContentType: UITextContentType? = nil
    @State private var isPasswordVisible: Bool = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            
            Text(title)
                .font(.subheadline)
                .foregroundColor(Color("tx-3"))
                .padding(.horizontal, 5)
   
            HStack(spacing: 12) {
                Image(systemName: iconName)
                    .foregroundColor(Color("tx-3"))
                
                Group {
                    if isPassword && !isPasswordVisible {
                        SecureField(placeholder, text: $text)
                    } else {
                        TextField(placeholder, text: $text)
                            .keyboardType(keyboardType)
                            .autocapitalization(isPassword || keyboardType == .emailAddress ? .none : .sentences)
                            .autocorrectionDisabled(isPassword || keyboardType == .emailAddress)
                    }
                }
                .textContentType(textContentType)
                .foregroundColor(.primary)
                .tint(.primary)
                .accentColor(.primary)
            
                if isPassword {
                    Button(action: { isPasswordVisible.toggle() }) {
                        Image(systemName: isPasswordVisible ? "eye" : "eye.slash")
                            .foregroundColor(Color("tx-3"))
                    }
                }
            }
            .padding()
            .background(Color(.secondarySystemBackground))
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color(.separator), lineWidth: 0.5)
            )
        }
    }
}
