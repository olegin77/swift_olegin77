//
//  SecuritySettingsScreenView.swift
//  tezco_ios
//
//  Security settings: devices, PIN code, cloud password. Matches Profile glass design.
//

import SwiftUI

struct SecuritySettingsScreenView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var showPinCodeSettings: Bool = false
    @State private var showActiveDevices: Bool = false

    var body: some View {
        ZStack {
            AppColors.appBackground
                .ignoresSafeArea()

            VStack(spacing: 0) {
                ScrollView {
                    VStack(spacing: 16) {
                        ProfileSection(title: "profileScreen.securityLogin".localized) {
                            ProfileMenuItem(
                                title: "securitySettings.devices".localized,
                                icon: "phone",
                                onPress: { showActiveDevices = true }
                            )
                            ProfileMenuItem(
                                title: "securitySettings.pinCodeSettings".localized,
                                icon: "lock",
                                onPress: { showPinCodeSettings = true }
                            )
                            ProfileMenuItem(
                                title: "securitySettings.changeCloudPassword".localized,
                                icon: "password",
                                onPress: { /* Handle change cloud password */ }
                            )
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
        .navigationTitle("profileScreen.securityLogin".localized)
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(isPresented: $showPinCodeSettings) {
            PinCodeSettingsScreenView()
        }
        .navigationDestination(isPresented: $showActiveDevices) {
            ActiveDevicesScreenView()
        }
    }
}
