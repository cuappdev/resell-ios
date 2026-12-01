//
//  SetupProfileView.swift
//  Resell
//
//  Created by Richie Sun on 9/16/24.
//

import PhotosUI
import SwiftUI

struct SetupProfileView: View {

    // MARK: - Properties

    @EnvironmentObject var router: Router
    @EnvironmentObject private var viewModel: SetupProfileViewModel

    @Binding var userDidLogin: Bool

    let user: User?

    // MARK: - UI

    var body: some View {
        VStack {
            profileImageView
                .padding(.vertical, 40)

            LabeledTextField(label: "Username", text: $viewModel.username)
                .padding(.bottom, 32)

            LabeledTextField(label: "Bio", maxCharacters: 255, frameHeight: 83, isMultiLine: true, text: $viewModel.bio)
                .padding(.bottom, 24)

            eulaView

            Spacer()

            PurpleButton(isActive: viewModel.checkInputIsValid(), text: "Next", horizontalPadding: 80) {
//                viewModel.createNewUser()
                router.push(.venmo)
            }
        }
        .padding(.horizontal, Constants.Spacing.horizontalPadding)
        .background(Constants.Colors.background)
        .sheet(isPresented: $viewModel.didShowWebView) {
            WebView(url: URL(string: "https://www.cornellappdev.com/license/resell")!)
                .edgesIgnoringSafeArea(.all)
        }
        .sheet(isPresented: $viewModel.didPresentError) {
            errorSheetView
        }
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("Setup your profile")
                    .font(Constants.Fonts.h3)
                    .foregroundStyle(Constants.Colors.textPrimary)
            }
        }
        .onAppear {
            viewModel.netid = user?.netid ?? ""
            viewModel.givenName = user?.givenName ?? ""
            viewModel.familyName = user?.familyName ?? ""
            viewModel.email = user?.email ?? ""
        }
        .endEditingOnTap()
    }

    private var profileImageView: some View {
        ZStack(alignment: .bottomTrailing) {
            Image(profilePicture: viewModel.selectedImage ?? .profilePlaceholder)
                .resizable()
                .frame(width: 132, height: 132)
                .background(Constants.Colors.stroke)
                .clipShape(.circle)

            Button {
                viewModel.didShowPhotosPicker = true
            } label: {
                Image("pencil.circle")
                    .shadow(radius: 2)
            }
            .buttonStyle(.borderless)
        }
        .photosPicker(isPresented: $viewModel.didShowPhotosPicker, selection: $viewModel.selectedItem, matching: .images, photoLibrary: .shared())
        .onChange(of: viewModel.selectedItem) { newItem in
            Task {
                await viewModel.updateUserProfile(newItem: newItem)
            }
        }
    }

    private var eulaView: some View {
        HStack(spacing: 0) {
            Button(action: { viewModel.didAgreeWithEULA.toggle() }) {
                ZStack {
                    Circle()
                        .fill(Constants.Colors.wash)
                        .frame(width: 24, height: 24)
                        .overlay {
                            Circle()
                                .stroke(Constants.Colors.resellPurple, lineWidth: 2.5)
                                .frame(width: 24, height: 24)
                        }

                    if viewModel.didAgreeWithEULA {
                        Circle()
                            .fill(Constants.Colors.resellPurple)
                            .frame(width: 17, height: 17)
                    }
                }
            }

            Text("I agree to Resell’s")
                .font(Constants.Fonts.title4)
                .foregroundStyle(Constants.Colors.textPrimary)
                .padding(.leading, 16)

            Button { viewModel.didShowWebView = true } label: {
                Text(UIScreen.width < 380 ? " EULA" : " End User License Agreement")
                    .font(Constants.Fonts.title4)
                    .foregroundStyle(Constants.Colors.resellPurple)
                    .underline()
            }
        }
    }

    private var errorSheetView: some View {
        VStack {
            Text(viewModel.errorText)
                .font(Constants.Fonts.h3)
                .multilineTextAlignment(.center)
                .frame(width: 190)
                .padding(.top, 48)

            Spacer()

            PurpleButton(text: "OK", horizontalPadding: 60) {
                Task {
                    viewModel.didPresentError = false
                }
            }
        }
        .presentationDetents([.height(200)])
        .presentationDragIndicator(.visible)
        .presentationCornerRadius(25)
    }
}
