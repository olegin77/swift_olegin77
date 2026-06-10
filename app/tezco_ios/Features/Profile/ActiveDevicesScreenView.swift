//
//  ActiveDevicesScreenView.swift
//  tezco_ios
//
//  Lists active devices from GET /devices. Matches Profile/Security glass design.
//

import SwiftUI

struct ActiveDevicesScreenView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var devices: [Device] = []
    @State private var isLoading = true
    @State private var errorMessage: String?
    @State private var selectedDevice: Device?
    @State private var isDeleting = false
    @State private var showDeleteConfirm = false
    @State private var deviceToDelete: Device?
    @State private var currentDeviceId: String?
    @State private var isDeletingAll = false
    @State private var showDeleteAllConfirm = false
    @State private var showDeleteErrorAlert = false
    @State private var deleteErrorMessage: String?

    private var currentDevice: Device? {
        // Prefer backend flag if present
        if let current = devices.first(where: { $0.isCurrent == true }) { return current }
        guard let id = currentDeviceId else { return nil }
        return devices.first { isSameDevice(id: $0.deviceId, current: id) }
    }

    private var otherDevices: [Device] {
        let current = currentDevice
        return devices.filter { current == nil || $0.deviceId != current!.deviceId }
    }

    /// Compares device IDs (normalized lowercase) so backend format matches our stored header value.
    private func isSameDevice(id: String, current: String) -> Bool {
        id.trimmingCharacters(in: .whitespaces).lowercased() == current.trimmingCharacters(in: .whitespaces).lowercased()
    }

    var body: some View {
        ZStack {
            AppColors.appBackground
                .ignoresSafeArea()

            VStack(spacing: 0) {
                ScrollView {
                    VStack(spacing: 16) {
                        if isLoading {
                            ProfileSection(title: "devicesScreen.title".localized) {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: AppColors.Home.darkTeal))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 24)
                            }
                        } else if let error = errorMessage {
                            EmptyStateView(
                                icon: "exclamationmark.triangle",
                                title: "error".localized,
                                subtitle: error,
                                action: "common.retry".localized,
                                onAction: { loadDevices() }
                            )
                            .padding(.horizontal, 12)
                        } else if devices.isEmpty {
                            EmptyStateView(
                                icon: "phone",
                                title: "devicesScreen.empty".localized,
                                subtitle: "devicesScreen.emptySubtitle".localized,
                                action: nil,
                                onAction: nil
                            )
                            .padding(.horizontal, 12)
                        } else {
                            if let current = currentDevice {
                                ProfileSection(title: "devicesScreen.thisDevice".localized) {
                                    VStack(spacing: 0) {
                                        Button(action: { selectedDevice = current }) {
                                            DeviceRowView(device: current)
                                        }
                                        .buttonStyle(.plain)
                                        if !otherDevices.isEmpty {
                                            Rectangle()
                                                .fill(AppColors.border)
                                                .frame(height: 1)
                                                .padding(.horizontal, 12)
                                            Button(action: { showDeleteAllConfirm = true }) {
                                                HStack(spacing: 8) {
                                                    if isDeletingAll {
                                                        ProgressView()
                                                            .progressViewStyle(CircularProgressViewStyle(tint: AppColors.Profile.logout))
                                                    } else {
                                                        Image(systemName: "hand.raised.fill")
                                                            .font(.system(size: 18, weight: .semibold))
                                                            .foregroundColor(AppColors.Profile.logout)
                                                        Text("devicesScreen.deleteAllOtherDevices".localized)
                                                            .font(.urbanist(size: 16, weight: .semibold))
                                                            .foregroundColor(AppColors.Profile.logout)
                                                            .lineSpacing(8)
                                                    }
                                                }
                                                .frame(maxWidth: .infinity, alignment: .leading)
                                            }
                                            .buttonStyle(.plain)
                                            .disabled(isDeletingAll)
                                            .padding(.top, 12)
                                            .padding(.horizontal, 12)
                                        }
                                    }
                                }
                            }
                            if !otherDevices.isEmpty {
                                ProfileSection(title: "devicesScreen.otherDevices".localized) {
                                    VStack(spacing: 0) {
                                        ForEach(Array(otherDevices.enumerated()), id: \.element.id) { index, device in
                                            if index > 0 {
                                                Rectangle()
                                                    .fill(AppColors.border)
                                                    .frame(height: 1)
                                                    .padding(.horizontal, 12)
                                            }
                                            Button(action: { selectedDevice = device }) {
                                                DeviceRowView(device: device)
                                            }
                                            .buttonStyle(.plain)
                                        }
                                    }
                                }
                            }
                        }
                    }
                    .padding(.vertical, 16)
                    .padding(.bottom, 100)
                }
                .scrollIndicators(.hidden)
                .scrollContentBackground(.hidden)
                .background(Color.clear)
            }
        }
        .navigationTitle("devicesScreen.title".localized)
        .navigationBarTitleDisplayMode(.inline)
        .task { loadDevices() }
        .onAppear {
            refreshCurrentDeviceId()
        }
        .sheet(item: $selectedDevice) { device in
            DeviceDetailSheet(
                device: device,
                isCurrentDevice: currentDeviceId.map { isSameDevice(id: device.deviceId, current: $0) } ?? false,
                isDeleting: isDeleting,
                onDelete: {
                    deviceToDelete = device
                    showDeleteConfirm = true
                },
                onDismiss: { selectedDevice = nil }
            )
        }
        .alert("devicesScreen.removeDevice".localized, isPresented: $showDeleteConfirm) {
            Button("cancel".localized, role: .cancel) {
                deviceToDelete = nil
            }
            Button("devicesScreen.removeDevice".localized, role: .destructive) {
                guard let device = deviceToDelete else { return }
                performDelete(device: device)
                deviceToDelete = nil
                showDeleteConfirm = false
            }
        } message: {
            Text("devicesScreen.removeConfirm".localized)
        }
        .alert("devicesScreen.deleteAllOtherDevices".localized, isPresented: $showDeleteAllConfirm) {
            Button("cancel".localized, role: .cancel) { }
            Button("devicesScreen.deleteAllOtherDevices".localized, role: .destructive) {
                performDeleteAll()
                showDeleteAllConfirm = false
            }
        } message: {
            Text("devicesScreen.deleteAllConfirm".localized)
        }
        .alert("error".localized, isPresented: $showDeleteErrorAlert) {
            Button("ok".localized, role: .cancel) {
                showDeleteErrorAlert = false
                deleteErrorMessage = nil
            }
        } message: {
            if let msg = deleteErrorMessage {
                Text(msg)
            }
        }
    }

    private func performDeleteAll() {
        isDeletingAll = true
        Task {
            do {
                _ = try await DeviceService.shared.deleteAllDevices()
                await MainActor.run {
                    if let current = currentDevice {
                        devices = [current]
                    }
                    isDeletingAll = false
                }
            } catch {
                await MainActor.run {
                    isDeletingAll = false
                    deleteErrorMessage = error.localizedDescription
                    showDeleteErrorAlert = true
                }
            }
        }
    }

    private func performDelete(device: Device) {
        isDeleting = true
        Task {
            do {
                _ = try await DeviceService.shared.deleteDevice(id: device.deviceId)
                await MainActor.run {
                    selectedDevice = nil
                    devices.removeAll { $0.deviceId == device.deviceId }
                    isDeleting = false
                }
            } catch {
                await MainActor.run {
                    isDeleting = false
                    deleteErrorMessage = error.localizedDescription
                    showDeleteErrorAlert = true
                }
            }
        }
    }

    private func refreshCurrentDeviceId() {
        // Use same source as APIClient: storage first (value sent in device-id header), then fallback.
        currentDeviceId = StorageService.shared.get(StorageKeys.deviceId)
            ?? UIDevice.current.identifierForVendor?.uuidString
    }

    private func loadDevices() {
        errorMessage = nil
        isLoading = true
        Task {
            do {
                let response = try await DeviceService.shared.getDevices()
                await MainActor.run {
                    isLoading = false
                    devices = response.data ?? []
                    // Refresh after request so we use the device ID that was actually sent in the request (getDeviceId() may have just written it).
                    refreshCurrentDeviceId()
                }
            } catch {
                await MainActor.run {
                    isLoading = false
                    errorMessage = error.localizedDescription
                }
            }
        }
    }
}

// MARK: - Device detail bottom sheet

private struct DeviceDetailSheet: View {
    let device: Device
    let isCurrentDevice: Bool
    let isDeleting: Bool
    let onDelete: () -> Void
    let onDismiss: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("devicesScreen.detailsTitle".localized)
                    .font(.urbanist(size: 18, weight: .bold))
                    .foregroundColor(AppColors.textPrimary)
                Spacer()
                Button(action: onDismiss) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 28))
                        .foregroundColor(AppColors.textSecondary)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 20)
            .padding(.bottom, 16)

            ScrollView {
                VStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 12) {
                        DetailRow(label: "devicesScreen.deviceName".localized, value: device.deviceName)
                        DetailRow(label: "devicesScreen.ipAddress".localized, value: device.ipAddress)
                        DetailRow(label: "devicesScreen.lastActive".localized, value: formatDate(device.lastActiveAt))
                        DetailRow(label: "devicesScreen.addedOn".localized, value: formatDate(device.createdAt))
                        DetailRow(label: "devicesScreen.deviceId".localized, value: device.deviceId)
                    }
                    .padding(12)
                    .glassCard(.surface)
                    .padding(.horizontal, 12)
                }
                .padding(.bottom, 24)
            }
            .scrollIndicators(.hidden)

            if !isCurrentDevice {
                Button(action: onDelete) {
                    HStack(spacing: 8) {
                        if isDeleting {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        } else {
                            Image(systemName: "trash.fill")
                                .font(.system(size: 16, weight: .semibold))
                            Text("devicesScreen.removeDevice".localized)
                                .font(.urbanist(size: 16, weight: .semibold))
                                .foregroundColor(.white)
                                .lineSpacing(8)
                        }
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .frame(maxWidth: .infinity)
                    .frame(height: 64)
                    .background((isDeleting ? AppColors.grey : AppColors.Profile.logout))
                    .cornerRadius(24)
                }
                .disabled(isDeleting)
                .padding(.horizontal, 12)
                .padding(.top, 16)
                .padding(.bottom, 34)
            }
        }
        .background(AppColors.appBackground)
        .presentationDetents(isCurrentDevice ? [.height(340)] : [.medium, .large])
        .presentationDragIndicator(.visible)
    }

    private func formatDate(_ raw: String) -> String {
        if let date = DateFormatterHelper.parseDate(raw) {
            let formatter = DateFormatter()
            formatter.locale = Locale.current
            formatter.dateStyle = .medium
            formatter.timeStyle = .short
            return formatter.string(from: date)
        }
        return raw
    }
}

// MARK: - Detail row (label + value)

private struct DetailRow: View {
    let label: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.urbanist(size: 12, weight: .semibold))
                .foregroundColor(AppColors.textSecondary)
            Text(value)
                .font(.urbanist(size: 15, weight: .regular))
                .foregroundColor(AppColors.textPrimary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Device row (matches ProfileMenuItem style)

private struct DeviceRowView: View {
    let device: Device

    var body: some View {
        HStack(spacing: 12) {
            Image("phone")
                .renderingMode(.template)
                .resizable()
                .scaledToFit()
                .foregroundColor(AppColors.textSecondary)
                .frame(width: 22, height: 22)

            VStack(alignment: .leading, spacing: 2) {
                Text(device.deviceName)
                    .font(.urbanist(size: 15, weight: .regular))
                    .foregroundColor(AppColors.textPrimary)
                Text(device.ipAddress + " · " + formattedLastActive(device.lastActiveAt))
                    .font(.urbanist(size: 13, weight: .regular))
                    .foregroundColor(AppColors.textSecondary)
            }

            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(AppColors.textSecondary)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 14)
    }

    private func formattedLastActive(_ raw: String) -> String {
        if let date = DateFormatterHelper.parseDate(raw) {
            let formatter = DateFormatter()
            formatter.locale = Locale.current
            formatter.dateStyle = .short
            formatter.timeStyle = .short
            return formatter.string(from: date)
        }
        return raw
    }
}
