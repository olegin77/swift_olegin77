import SwiftUI

enum NotificationType {
    case success
    case error
    case info
    case warning
    
    var color: Color {
        switch self {
        case .success:
            return AppColors.green
        case .error:
            return AppColors.red
        case .info:
            return AppColors.primaryButton
        case .warning:
            return AppColors.orange
        }
    }
    
    var icon: String {
        switch self {
        case .success:
            return "checkmark.circle.fill"
        case .error:
            return "exclamationmark.circle.fill"
        case .info:
            return "info.circle.fill"
        case .warning:
            return "exclamationmark.triangle.fill"
        }
    }
}

struct NotificationAlert: View {
    let type: NotificationType
    let message: String
    @Binding var isPresented: Bool
    
    var body: some View {
        if isPresented {
            HStack(spacing: 12) {
                Image(systemName: type.icon)
                    .font(.system(size: 20))
                    .foregroundColor(.white)
                
                Text(message)
                    .font(.urbanist(size: 14, weight: .medium))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.leading)
                    .lineLimit(3)
                
                Spacer()
                
                Button(action: {
                    withAnimation {
                        isPresented = false
                    }
                }) {
                    Image(systemName: "xmark")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.white.opacity(0.8))
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(type.color)
            .cornerRadius(12)
            .shadow(color: Color.black.opacity(0.1), radius: 8, x: 0, y: 4)
            .padding(.horizontal, 16)
            .transition(.move(edge: .top).combined(with: .opacity))
            .zIndex(1000)
        }
    }
}

struct NotificationAlertModifier: ViewModifier {
    @Binding var notification: NotificationAlertData?
    @State private var workItem: DispatchWorkItem?
    
    func body(content: Content) -> some View {
        content
            .overlay(
                VStack {
                    if let notification = notification {
                        NotificationAlert(
                            type: notification.type,
                            message: notification.message,
                            isPresented: Binding(
                                get: { self.notification != nil },
                                set: { if !$0 { self.notification = nil } }
                            )
                        )
                        .padding(.top, 8)
                    }
                    Spacer()
                }
                .animation(.spring(response: 0.3, dampingFraction: 0.7), value: notification != nil)
            )
            .onChange(of: notification) { newValue in
                if newValue != nil {
                    showNotification()
                }
            }
    }
    
    private func showNotification() {
        // Cancel previous work item
        workItem?.cancel()
        
        // Auto-dismiss after 4 seconds
        let newWorkItem = DispatchWorkItem {
            withAnimation {
                notification = nil
            }
        }
        workItem = newWorkItem
        DispatchQueue.main.asyncAfter(deadline: .now() + 4.0, execute: newWorkItem)
    }
}

struct NotificationAlertData: Equatable {
    let type: NotificationType
    let message: String
    
    static func == (lhs: NotificationAlertData, rhs: NotificationAlertData) -> Bool {
        lhs.type.icon == rhs.type.icon && lhs.message == rhs.message
    }
}

extension View {
    func notificationAlert(_ notification: Binding<NotificationAlertData?>) -> some View {
        modifier(NotificationAlertModifier(notification: notification))
    }
}
