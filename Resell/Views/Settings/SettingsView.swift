//
//  SettingsView.swift
//  Resell
//
//  Created by Richie Sun on 9/23/24.
//

import SwiftUI

struct SettingsView: View {

    // MARK: - Properties

    @EnvironmentObject var router: Router
    @EnvironmentObject var mainViewModel: MainViewModel
    @StateObject private var viewModel = SettingsViewModel()

    let isAccountSettings: Bool

    // MARK: - Init

    init(isAccountSettings: Bool) {
        self.isAccountSettings = isAccountSettings
    }

    // MARK: - UI

    var body: some View {
        VStack(spacing: 0) {
            ForEach(isAccountSettings ? viewModel.accountSettings : viewModel.settings, id: \.self) { setting in
                switch setting {
                case .accountSettings:
                    settingsRow(title: "Account Settings", icon: "user") {
                        router.push(.settings(true))
                    }
                case .appearance:
                    appearanceRow
                case .editProfile:
                    settingsRow(title: "Edit Profile", icon: "edit") {
                        router.push(.editProfile)
                    }
                case .deleteAccount:
                    settingsRow(isRed: true, title: "Delete Account", icon: "") {
                        withAnimation { viewModel.didShowDeleteAccountView = true }
                    }
                case .sendFeedback:
                    settingsRow(title: "Send Feedback", icon: "feedback") {
                        router.push(.feedback)
                    }
                case .blockedUsers:
                    settingsRow(title: "Blocked Users", icon: "slash") {
                        router.push(.blockedUsers)
                    }
                case .eula:
                    settingsRow(title: "Terms and Conditions", icon: "terms") {
                        viewModel.didShowWebView = true
                    }
                case .logout:
                    settingsRow(title: "Log Out", icon: "logout") {
                        viewModel.didShowLogoutView = true
                    }
                }
            }

            Spacer()
        }
        .background(Constants.Colors.background)
        .navigationTitle(isAccountSettings ? "Account Settings" : "Settings")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                BackButton()
            }
        }
        .sheet(isPresented: $viewModel.didShowWebView) {
            WebView(url: URL(string: "https://www.cornellappdev.com/license/resell")!)
                .edgesIgnoringSafeArea(.all)
        }
        .sheet(isPresented: $viewModel.didShowLogoutView) {
            logoutView
        }
        .popupModal(isPresented: $viewModel.didShowDeleteAccountView) {
            popupModalContent
                .padding(Constants.Spacing.horizontalPadding)
        }
    }

    private func settingsRow(isRed: Bool = false, title: String, icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action, label: {
            HStack(alignment: .top, spacing: 0) {
                if !isRed {
                    Icon(image: icon)
                        .foregroundStyle(Constants.Colors.textPrimary)
                        .padding(.trailing, 24)
                }

                Text(title)
                    .font(Constants.Fonts.body1)
                    .foregroundStyle(isRed ? Constants.Colors.errorRed : Constants.Colors.textPrimary)

                Spacer()

                if !isRed {
                    Image(systemName: "chevron.right")
                        .foregroundColor(Constants.Colors.textPrimary)
                }
            }
            .padding(.horizontal, Constants.Spacing.horizontalPadding)
            .padding(.vertical, 18.5)
            .background(Constants.Colors.background)
        })
    }

    private var appearanceRow: some View {
        HStack(spacing: 0) {
            Image(systemName: "circle.lefthalf.filled")
                .resizable()
                .scaledToFit()
                .frame(width: 22, height: 22)
                .frame(width: 24, height: 24)
                .padding(.trailing, 24)

            Text("Appearance")
                .font(Constants.Fonts.body1)

            Spacer()

            Menu {
                Picker("Appearance", selection: $viewModel.appearance) {
                    ForEach(AppearancePreference.allCases) { preference in
                        Text(preference.title).tag(preference)
                    }
                }
            } label: {
                HStack(spacing: 4) {
                    Text(viewModel.appearance.title)
                        .font(Constants.Fonts.body2)
                    Image(systemName: "chevron.up.chevron.down")
                        .font(.footnote)
                }
                .foregroundStyle(Constants.Colors.secondaryGray)
            }
        }
        .foregroundStyle(Constants.Colors.textPrimary)
        .padding(.horizontal, Constants.Spacing.horizontalPadding)
        .padding(.vertical, 18.5)
        .background(Constants.Colors.background)
    }

    private var logoutView: some View {
        VStack(spacing: 24) {
            Text("Log out of Resell?")
                .font(Constants.Fonts.h3)
                .foregroundStyle(Constants.Colors.textPrimary)
                .multilineTextAlignment(.center)
                .frame(width: 190)
                .padding(.top, 48)

            PurpleButton(isAlert: true, text: "Logout", horizontalPadding: 70) {
                viewModel.logout()
                NotificationCenter.default.post(name: Constants.Notifications.LogoutUser, object: nil)
                router.popToRoot()
            }

            Button{
                withAnimation {
                    viewModel.didShowLogoutView = false
                }
            } label: {
                Text("Cancel")
                    .font(Constants.Fonts.title1)
                    .foregroundStyle(Constants.Colors.textPrimary)
            }
        }
        .background(Constants.Colors.background)
        .presentationDetents([.height(200)])
        .presentationDragIndicator(.visible)
        .presentationCornerRadius(25)
        .presentationBackground(Constants.Colors.surface)
    }

    private var popupModalContent: some View {
        VStack(spacing: 16) {
            Text("Delete Account")
                .font(Constants.Fonts.h3)
                .foregroundStyle(Constants.Colors.textPrimary)

            Text("Once deleted, your account cannot be recovered. Enter your username to proceed with deletion.")
                .font(Constants.Fonts.body2)
                .foregroundStyle(Constants.Colors.textPrimary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 12)

            TextField("", text: $viewModel.confirmUsernameText)
                .font(Constants.Fonts.body2)
                .foregroundStyle(Constants.Colors.textPrimary)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .overlay {
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Constants.Colors.secondaryGray, lineWidth: 0.5)
                }

            Button {
                guard viewModel.confirmUsernameText == CurrentUserProfileManager.shared.username else { return }
                viewModel.deleteAccount()
                mainViewModel.selection = Router.Tab.home.rawValue
                mainViewModel.userDidLogin = false
            } label: {
                Text("Delete Account")
                    .font(Constants.Fonts.title1)
                    .foregroundStyle(Constants.Colors.white)
                    .padding(.horizontal, 70)
                    .padding(.vertical, 14)
                    .background(viewModel.confirmUsernameText == CurrentUserProfileManager.shared.username
                        ? Constants.Colors.errorRed
                        : Constants.Colors.errorRed.opacity(0.4))
                    .clipShape(.capsule)
            }
            .disabled(viewModel.confirmUsernameText != CurrentUserProfileManager.shared.username)
            

            Button {
                viewModel.togglePopup(isPresenting: false)
            } label: {
                Text("Cancel")
                    .font(Constants.Fonts.title1)
                    .foregroundStyle(Constants.Colors.secondaryGray)
            }
        }
        .frame(width: 300)
    }
}
