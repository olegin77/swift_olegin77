import SwiftUI

struct PersonalDataScreenView: View {
    let onComplete: (() -> Void)?
    var onBackToLogin: (() -> Void)? = nil
    @ObservedObject private var localization = Localization.shared
    @State private var propertySettings: [PropertySetting] = []
    @State private var groupedProperties: [String: [PropertySetting]] = [:]
    @State private var formData: [String: String] = [:]
    @State private var fieldErrors: [String: String] = [:]
    @State private var isLoading: Bool = false
    @State private var showError: Bool = false
    @State private var errorMessage: String = ""
    @State private var focusedField: String? = nil
    
    private let accountService = AccountService.shared
    
    init(onComplete: (() -> Void)? = nil, onBackToLogin: (() -> Void)? = nil) {
        self.onComplete = onComplete
        self.onBackToLogin = onBackToLogin
    }
    
    var body: some View {
        ZStack {
            AppColors.appBackground
                .ignoresSafeArea()
                .onTapGesture {
                    hideKeyboard()
                }
            
            if isLoading && propertySettings.isEmpty {
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
            } else {
                ScrollView {
                    VStack(spacing: 24) {
                        // Title
                        Text("personal_data_title".localized)
                            .font(.custom("Urbanist", size: 24))
                            .fontWeight(.bold)
                            .foregroundColor(AppColors.textPrimary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, 16)
                            .padding(.top, 20)
                        
                        // Form Groups
                        ForEach(Array(groupedProperties.keys.sorted()), id: \.self) { groupName in
                            if let properties = groupedProperties[groupName], !properties.isEmpty {
                                PropertyGroupCard(
                                    groupName: groupName,
                                    properties: properties,
                                    formData: $formData,
                                    fieldErrors: $fieldErrors,
                                    focusedField: $focusedField,
                                    onFieldChange: { propertyName, value in
                                        validateField(propertyName: propertyName, value: value)
                                    }
                                )
                            }
                        }
                        
                        // Submit Button
                        GradientButton(
                            buttonText: "submit".localized,
                            onPress: submitForm,
                            disabled: !isFormValid,
                            loading: isLoading
                        )
                        .padding(.horizontal, 24)
                        .padding(.bottom, 12)

                        if let onBackToLogin = onBackToLogin {
                            Button(action: onBackToLogin) {
                                Text("back_to_login".localized)
                                    .font(.urbanist(size: 15, weight: .medium))
                                    .foregroundColor(AppColors.textSecondary)
                            }
                            .padding(.bottom, 40)
                        }
                    }
                }
                .scrollIndicators(.hidden)
                .scrollDismissesKeyboard(.interactively)
                .dismissKeyboardOnTap()
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("personal_data".localized)
                    .font(.custom("Urbanist", size: 18))
                    .fontWeight(.semibold)
                    .foregroundColor(AppColors.textPrimary)
            }
        }
        .enableSwipeBack()
        .onAppear {
            loadPropertySettings()
        }
        .alert("error".localized, isPresented: $showError) {
            Button("ok".localized, role: .cancel) { }
        } message: {
            Text(errorMessage)
        }
    }
    
    private var isFormValid: Bool {
        // Check if all required fields are filled and valid
        for (_, properties) in groupedProperties {
            for property in properties where property.isRequired {
                let value = formData[property.propertyName] ?? ""
                if value.isEmpty {
                    return false
                }
                // Check if field has validation error
                if let error = fieldErrors[property.propertyName], !error.isEmpty {
                    return false
                }
            }
        }
        return true
    }
    
    private func validateField(propertyName: String, value: String) {
        var error: String = ""
        
        switch propertyName {
        case "email":
            if !value.isEmpty && !isValidEmail(value) {
                error = "invalid_email".localized
            }
        case "date_of_birth", "birth_date", "birthday", "dob":
            if !value.isEmpty && !isValidDate(value) {
                error = "invalid_date".localized
            }
        case "passport", "passport_number":
            if !value.isEmpty && !isValidPassport(value) {
                error = "invalid_passport".localized
            }
        default:
            break
        }
        
        if error.isEmpty {
            fieldErrors.removeValue(forKey: propertyName)
        } else {
            fieldErrors[propertyName] = error
        }
    }
    
    private func isValidEmail(_ email: String) -> Bool {
        let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let emailPredicate = NSPredicate(format:"SELF MATCHES %@", emailRegex)
        return emailPredicate.evaluate(with: email)
    }
    
    private func isValidDate(_ date: String) -> Bool {
        // Check if date is in format DD.MM.YYYY
        let formatter = DateFormatter()
        formatter.dateFormat = "dd.MM.yyyy"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        
        if let parsedDate = formatter.date(from: date) {
            // Validate date is reasonable (not in future, not too old)
            let calendar = Calendar.current
            let now = Date()
            let hundredYearsAgo = calendar.date(byAdding: .year, value: -100, to: now) ?? now
            
            return parsedDate <= now && parsedDate >= hundredYearsAgo
        }
        return false
    }
    
    private func isValidPassport(_ passport: String) -> Bool {
        // Format: 2 capital letters + 7 numbers (e.g., "AB1234567")
        let passportRegex = "^[A-Z]{2}[0-9]{7}$"
        let passportPredicate = NSPredicate(format:"SELF MATCHES %@", passportRegex)
        return passportPredicate.evaluate(with: passport)
    }
    
    private func loadPropertySettings() {
        isLoading = true
        
        Task {
            do {
                let response = try await accountService.getPropertySettings()
                
                await MainActor.run {
                    isLoading = false
                    // Filter only required properties
                    let requiredProperties = response.data?.filter { $0.isRequired } ?? []
                    propertySettings = requiredProperties
                    
                    // Group by group field
                    groupedProperties = Dictionary(grouping: requiredProperties) { $0.group }
                }
            } catch {
                await MainActor.run {
                    isLoading = false
                    errorMessage = error.localizedDescription
                    showError = true
                }
            }
        }
    }
    
    private func submitForm() {
        // Store form data and property settings for later use in account creation
        let storage = StorageService.shared
        storage.setPersonalData(formData)
        storage.setPropertySettings(propertySettings)
        
        // Navigate to photo identity screen after submitting personal data
        onComplete?()
    }
    
    private func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}

// MARK: - Property Group Card

struct PropertyGroupCard: View {
    let groupName: String
    let properties: [PropertySetting]
    @Binding var formData: [String: String]
    @Binding var fieldErrors: [String: String]
    @Binding var focusedField: String?
    let onFieldChange: (String, String) -> Void
    @ObservedObject private var localization = Localization.shared
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            // Group Title
            Text(formatGroupName(groupName))
                .font(.custom("Urbanist", size: 18))
                .fontWeight(.bold)
                .foregroundColor(AppColors.textPrimary)
            
            // Properties
            VStack(spacing: 16) {
                ForEach(properties, id: \.id) { property in
                    PropertyInputField(
                        property: property,
                        value: Binding(
                            get: { formData[property.propertyName] ?? "" },
                            set: { newValue in
                                let formattedValue = formatValue(for: property.propertyName, value: newValue)
                                formData[property.propertyName] = formattedValue
                                onFieldChange(property.propertyName, formattedValue)
                            }
                        ),
                        isFocused: Binding(
                            get: { focusedField == property.propertyName },
                            set: { focusedField = $0 ? property.propertyName : nil }
                        ),
                        error: fieldErrors[property.propertyName]
                    )
                }
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .background(AppColors.surface)
        .cornerRadius(24)
        .padding(.horizontal, 16)
    }

    private func formatGroupName(_ name: String) -> String {
        // Try to get localized group name, fallback to formatted name
        let localizedKey = "group_\(name.lowercased())"
        let localized = localizedKey.localized
        
        // If localization exists and is different from key, use it
        if localized != localizedKey {
            return localized
        }
        
        // Otherwise, capitalize first letter and replace underscores with spaces
        return name.capitalized.replacingOccurrences(of: "_", with: " ")
    }
    
    private func formatValue(for propertyName: String, value: String) -> String {
        switch propertyName {
        case "passport", "passport_number":
            return formatPassport(value)
        default:
            return value
        }
    }
    
    private func formatPassport(_ value: String) -> String {
        // Remove non-alphanumeric characters
        let cleaned = value.uppercased().filter { $0.isLetter || $0.isNumber }
        
        // Limit to 9 characters (2 letters + 7 numbers)
        let limited = String(cleaned.prefix(9))
        
        // Ensure first 2 are letters, rest are numbers
        var result = ""
        var letterCount = 0
        var numberCount = 0
        
        for char in limited {
            if char.isLetter && letterCount < 2 {
                result.append(char)
                letterCount += 1
            } else if char.isNumber && letterCount == 2 && numberCount < 7 {
                result.append(char)
                numberCount += 1
            }
        }
        
        return result
    }
}

// MARK: - Property Input Field

struct PropertyInputField: View {
    let property: PropertySetting
    @Binding var value: String
    @Binding var isFocused: Bool
    let error: String?
    @State private var showDatePicker: Bool = false
    @State private var selectedDate: Date = Date()
    @State private var keyboardType: UIKeyboardType = .default
    @ObservedObject private var localization = Localization.shared
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Label
            HStack(spacing: 4) {
                Text(localizedLabel)
                    .font(.custom("Urbanist", size: 14))
                    .fontWeight(.medium)
                    .foregroundColor(AppColors.textPrimary)
                
                if property.isRequired {
                    Text("*")
                        .font(.custom("Urbanist", size: 14))
                        .foregroundColor(Color.red)
                }
            }
            
            if isDateField(property.propertyName) {
                // Birthday: tappable row, opens calendar (no text input)
                tappableDateRow
            } else {
                CustomInput(
                    text: $value,
                    placeholder: getPlaceholder(for: property.propertyName),
                    rightIcon: nil,
                    rightIconAction: nil,
                    keyboardType: keyboardType,
                    textContentType: getTextContentType(for: property.propertyName),
                    externalFocused: Binding(
                        get: { isFocused },
                        set: { isFocused = $0 }
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 24)
                        .stroke(error != nil ? Color.red : Color.clear, lineWidth: 1)
                )
                .onChange(of: value) { _, newValue in
                    if isPassportField(property.propertyName) {
                        let letterCount = newValue.filter { $0.isLetter }.count
                        if letterCount >= 2 && keyboardType != .numberPad {
                            keyboardType = .numberPad
                        } else if letterCount < 2 && keyboardType != .default {
                            keyboardType = .default
                        }
                    }
                }
            }
            
            // Error message
            if let error = error {
                Text(error)
                    .font(.custom("Urbanist", size: 12))
                    .foregroundColor(Color.red)
                    .padding(.leading, 4)
            }
        }
        .onAppear {
            keyboardType = getInitialKeyboardType(for: property.propertyName)
            if isDateField(property.propertyName) {
                let formatter = DateFormatter()
                formatter.dateFormat = "dd.MM.yyyy"
                formatter.locale = Locale(identifier: "en_US_POSIX")
                let defaultDate = formatter.date(from: "01.01.2000")!
                if !value.isEmpty, let date = formatter.date(from: value) {
                    selectedDate = date
                } else {
                    selectedDate = defaultDate
                }
            }
        }
        .sheet(isPresented: $showDatePicker) {
            DatePickerSheet(
                selectedDate: $selectedDate,
                onDateSelected: { date in
                    let formatter = DateFormatter()
                    formatter.dateFormat = "dd.MM.yyyy"
                    value = formatter.string(from: date)
                    showDatePicker = false
                }
            )
        }
    }
    
    /// Tappable row for birthday: shows value or placeholder, calendar icon; tap opens date picker.
    private var tappableDateRow: some View {
        HStack(spacing: 8) {
            Text(value.isEmpty ? getPlaceholder(for: property.propertyName) : value)
                .font(.urbanist(size: 16, weight: .regular))
                .foregroundColor(value.isEmpty ? Color(hex: "#717680") : AppColors.textPrimary)
            Spacer(minLength: 0)
            Image(systemName: "calendar")
                .frame(width: 20, height: 20)
                .foregroundColor(AppColors.primaryButton)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .frame(height: 64)
        .frame(maxWidth: .infinity)
        .background(AppColors.surface)
        .overlay(
            RoundedRectangle(cornerRadius: 24)
                .stroke(error != nil ? Color.red : AppColors.border, lineWidth: 1)
        )
        .cornerRadius(24)
        .contentShape(Rectangle())
        .onTapGesture {
            showDatePicker = true
        }
    }

    private var localizedLabel: String {
        let key = "prop_\(property.propertyName)"
        let localized = key.localized
        return localized != key ? localized : property.propertyDesc
    }

    private func isDateField(_ propertyName: String) -> Bool {
        return propertyName == "date_of_birth" || propertyName == "birth_date" || propertyName == "birthday" || propertyName == "dob"
    }
    
    private func isPassportField(_ propertyName: String) -> Bool {
        return propertyName == "passport" || propertyName == "passport_number"
    }
    
    private func getPlaceholder(for propertyName: String) -> String {
        switch propertyName {
        case "passport", "passport_number":
            return "AB1234567"
        case "date_of_birth", "birth_date", "birthday", "dob":
            return "dd.mm.yyyy"
        default:
            return property.propertyDesc
        }
    }
    
    private func getInitialKeyboardType(for propertyName: String) -> UIKeyboardType {
        switch propertyName {
        case "email":
            return .emailAddress
        case "postal_code":
            return .numberPad
        case "passport", "passport_number":
            // Start with default keyboard, will switch to numberPad after 2 letters
            let letterCount = value.filter { $0.isLetter }.count
            return letterCount >= 2 ? .numberPad : .default
        default:
            return .default
        }
    }
    
    private func getKeyboardType(for propertyName: String) -> UIKeyboardType {
        switch propertyName {
        case "email":
            return .emailAddress
        case "postal_code":
            return .numberPad
        case "passport", "passport_number":
            return .default // Will be handled dynamically
        default:
            return .default
        }
    }
    
    private func getTextContentType(for propertyName: String) -> UITextContentType? {
        switch propertyName {
        case "email":
            return .emailAddress
        case "postal_code":
            return .postalCode
        default:
            return nil
        }
    }
}

// MARK: - Date Picker Sheet

struct DatePickerSheet: View {
    @Binding var selectedDate: Date
    let onDateSelected: (Date) -> Void
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                DatePicker(
                    "select_date".localized,
                    selection: $selectedDate,
                    displayedComponents: .date
                )
                .datePickerStyle(.wheel)
                .labelsHidden()
                .padding(.horizontal)
                
                Spacer(minLength: 16)
                
                GradientButton(
                    buttonText: "done".localized,
                    onPress: {
                        onDateSelected(selectedDate)
                    }
                )
                .frame(maxWidth: .infinity)
                .padding(.horizontal, 24)
                .padding(.top, 16)
                .padding(.bottom, 8)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .navigationTitle("select_date".localized)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("cancel".localized) {
                        dismiss()
                    }
                }
            }
        }
        .presentationDetents([.height(400), .large])
        .presentationDragIndicator(.visible)
    }
}

#Preview {
    NavigationStack {
        PersonalDataScreenView()
    }
}
