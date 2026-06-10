import SwiftUI

struct CustomInput: View {

    @Binding var text: String

    var placeholder: String
    var leftIcon: String? = nil
    var rightIcon: String? = nil
    var rightIconAction: (() -> Void)? = nil
    var prefix: String? = nil
    var suffix: String? = nil

    var keyboardType: UIKeyboardType = .default
    var textContentType: UITextContentType? = nil

    var isSecure: Bool = false
    var maxLength: Int? = nil

    /// Formatter applied on every change (handled via onChange)
    var formatWhileTyping: ((String) -> String)? = nil

    @FocusState private var internalFocused: Bool
    var externalFocused: Binding<Bool>? = nil

    @State private var isPasswordVisible: Bool = false
    @State private var currentKeyboardType: UIKeyboardType = .default


    // MARK: - UI

    var body: some View {

        HStack(spacing: 8) {

            // Left icon
            if let leftIcon = leftIcon {
                Image(systemName: leftIcon)
                    .frame(width: 20, height: 20)
                    .foregroundColor(Color(hex: "#717680"))
            }

            // Prefix
            if let prefix = prefix {
                Text(prefix)
                    .font(.custom("Urbanist", size: 16))
                    .foregroundColor(AppColors.textPrimary)
            }


            // Input field
            Group {

                if isSecure && !isPasswordVisible {

                    SecureField(placeholder, text: $text)
                        .inputStyle()

                } else {

                    TextField(placeholder, text: $text)
                        .inputStyle()
                }
            }
            .keyboardType(currentKeyboardType)
            .textContentType(textContentType)
            .focused($internalFocused)
            .accentColor(AppColors.primaryButton)

            // Live formatting
            .onChange(of: text) { newValue in

                var result = newValue

                // Apply formatter if exists
                if let formatter = formatWhileTyping {
                    result = formatter(result)
                }

                // Apply max length
                if let max = maxLength {
                    if result.count > max {
                        result = String(result.prefix(max))
                    }
                }

                // Prevent infinite loop
                if result != newValue {
                    text = result
                    return
                }

                // Close keyboard ONLY when max reached
                if let max = maxLength, result.count == max {
                    DispatchQueue.main.async {
                        internalFocused = false
                    }
                }
            }


            // Suffix
            if let suffix = suffix {
                Text(suffix)
                    .font(.urbanist(size: 16, weight: .regular))
                    .foregroundColor(AppColors.textPrimary)
            }


            // Right icon
            if isSecure {

                Button {
                    isPasswordVisible.toggle()
                } label: {
                    Image(systemName: isPasswordVisible ? "eye.slash.fill" : "eye.fill")
                        .frame(width: 20, height: 20)
                        .foregroundColor(Color(hex: "#717680"))
                }

            } else if let rightIcon = rightIcon {

                if let action = rightIconAction {

                    Button(action: action) {
                        Image(systemName: rightIcon)
                            .frame(width: 20, height: 20)
                            .foregroundColor(AppColors.primaryButton)
                    }

                } else {

                    Image(systemName: rightIcon)
                        .frame(width: 16, height: 16)
                        .foregroundColor(Color(hex: "#717680"))
                }
            }
        }

        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .frame(minHeight: 64)

        .contentShape(Rectangle())

        .onTapGesture {
            internalFocused = true
        }

        .background(AppColors.surface)

        .overlay(
            RoundedRectangle(cornerRadius: 24)
                .stroke(
                    internalFocused
                    ? AppColors.primaryButton
                    : AppColors.border,
                    lineWidth: 1
                )
        )

        .cornerRadius(24)

        .onChange(of: internalFocused) { newValue in
            externalFocused?.wrappedValue = newValue
        }

        .onAppear {

            currentKeyboardType = keyboardType

            if externalFocused?.wrappedValue == true {
                internalFocused = true
            }
        }
    }
}


// MARK: - Amount Formatter

extension CustomInput {
    /// Formats a raw string for amount input: replaces commas with dots,
    /// strips non-numeric characters, allows only one dot, and removes leading zeros.
    static func formatAmount(_ raw: String) -> String {
        var s = raw.replacingOccurrences(of: ",", with: ".")
        // Allow only digits and the first dot
        var dotSeen = false
        s = String(s.filter { char in
            if char == "." {
                guard !dotSeen else { return false }
                dotSeen = true
                return true
            }
            return char.isNumber
        })
        // Prepend "0" if value starts with a dot (e.g. ".5" → "0.5")
        if s.hasPrefix(".") { s = "0" + s }
        // Strip extra leading zeros, but keep "0." prefix intact (e.g. "007" → "7")
        if s.hasPrefix("0") && s.count > 1 && !s.hasPrefix("0.") {
            s = String(s.drop(while: { $0 == "0" }))
            if s.isEmpty || s.hasPrefix(".") { s = "0" + s }
        }
        return s
    }
}

// MARK: - TextField Style Helper

private extension View {

    func inputStyle() -> some View {

        self
            .font(.urbanist(size: 16, weight: .regular))
            .foregroundColor(AppColors.textPrimary)
            .lineSpacing(8)
    }
}
