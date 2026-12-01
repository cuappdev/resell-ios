//
//  SellView.swift
//  Resell
//
//  Created by Andrew Gao on 9/3/26.
//

import PhotosUI
import SwiftUI

private enum SellLayout {
    static let photoSlotSpacing: CGFloat = 15
    static let formSpacing: CGFloat = 20
    static let fieldLabelSpacing: CGFloat = 12
    static let fieldHeight: CGFloat = 43
    static let fieldHorizontalPadding: CGFloat = 17
    static let pricePillWidth: CGFloat = 128
    static let pricePillVerticalPadding: CGFloat = 10
    static let descriptionLabelSpacing: CGFloat = 8
    static let descriptionHeight: CGFloat = 128
    static let descriptionCornerRadius: CGFloat = 10
    static let descriptionHorizontalPadding: CGFloat = 13
    static let descriptionVerticalPadding: CGFloat = 16
    /// TextEditor's built-in text inset, subtracted so typed text lines up with the placeholder.
    static let textEditorInset = CGSize(width: 5, height: 8)
    static let publishButtonWidth: CGFloat = 200
    static let publishButtonHeight: CGFloat = 49
}

struct SellView: View {

    // MARK: - Properties

    @EnvironmentObject private var router: Router
    @StateObject private var viewModel = ViewModel()

    @State private var selectionSheetHeights: [ViewModel.SelectionField: CGFloat] = [:]

    private let formTopID = "sellFormTop"

    @Environment(\.displayScale) private var displayScale

    // MARK: - UI

    var body: some View {
        ScrollView {
            ScrollViewReader { scrollProxy in
                VStack(alignment: .leading, spacing: 24) {
                    header
                        .id(formTopID)

                    Group {
                        photosSection
                        formSection
                    }
                    .allowsHitTesting(!viewModel.isPublishing)

                    publishButton
                }
                .padding(.horizontal, Constants.Spacing.horizontalPadding)
                .padding(.vertical, 12)
                .contentShape(Rectangle())
                .endEditingOnTap()
                // Jumps while the posted screen is still covering the form, so the
                // user returns to a fresh form at the top without seeing the scroll.
                .onChange(of: viewModel.publishedListing == nil) { isDismissed in
                    guard isDismissed else { return }
                    scrollProxy.scrollTo(formTopID, anchor: .top)
                }
            }
        }
        .scrollDismissesKeyboard(.interactively)
        .background(Constants.Colors.background)
        .toolbar(.hidden, for: .navigationBar)
        .photosPicker(
            isPresented: $viewModel.isShowingPhotosPicker,
            selection: $viewModel.selectedItems,
            maxSelectionCount: viewModel.remainingImageSlots,
            matching: .images,
            photoLibrary: .shared()
        )
        .sheet(isPresented: $viewModel.isShowingCamera) {
            ImagePicker(sourceType: .camera, selectedImages: $viewModel.capturedImages)
        }
        .onChange(of: viewModel.selectedItems) { _ in Task { await viewModel.loadImages(displayScale: displayScale) } }
        .onChange(of: viewModel.capturedImages) { _ in Task { await viewModel.addCapturedImages() } }
        .onChange(of: viewModel.price) { _ in viewModel.normalizePrice() }
        .background { selectionSheetSizer }
        .sheet(item: $viewModel.activeSelectionField) { field in
            selectionSheet(for: field)
        }
        .fullScreenCover(item: $viewModel.publishedListing, onDismiss: pushPendingProductDetails) { listing in
            ListingPostedView(
                listing: listing,
                isOpeningListing: viewModel.isOpeningPublishedListing,
                isShowingOpenListingError: $viewModel.isShowingOpenListingError,
                onViewListing: { Task { await viewModel.viewPublishedListing() } },
                onSellSomethingElse: viewModel.dismissPublishedListing
            )
        }
        .alert("Couldn't post your listing", isPresented: $viewModel.isShowingPublishError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Check your connection and try again.")
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Sell")
                .font(Constants.Fonts.h1)
                .foregroundStyle(Constants.Colors.textPrimary)

            Text("Give the people what they want")
                .font(Constants.Fonts.h3)
                .foregroundStyle(Constants.Colors.mutedGray)
        }
    }

    private var photosSection: some View {
        VStack(spacing: 12) {
            photosTitleRow
            photoStrip

            Text("Start with your best shot")
                .font(Constants.Fonts.title3)
                .foregroundStyle(Constants.Colors.mutedGray)
        }
    }

    private var photosTitleRow: some View {
        HStack {
            fieldLabel("Photos")

            Spacer()

            Text(viewModel.photoCountText)
                .font(Constants.Fonts.title3)
                .foregroundStyle(Constants.Colors.mutedGray)
        }
    }

    private var photoStrip: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: SellLayout.photoSlotSpacing) {
                ForEach(viewModel.photoSlots.indices, id: \.self) { index in
                    photoSlot(at: index)
                }
            }
            .padding(.horizontal, Constants.Spacing.horizontalPadding)
            .padding(.vertical, PhotoSlotView.shadowRadius * 2)
        }
        .scrollDisabled(!viewModel.isPhotoStripScrollable)
        .padding(.horizontal, -Constants.Spacing.horizontalPadding)
        .padding(.vertical, -PhotoSlotView.shadowRadius * 2)
    }

    /// The image source dialog hangs off the Add card so iOS anchors it there.
    @ViewBuilder
    private func photoSlot(at index: Int) -> some View {
        let content = viewModel.photoSlots[index]
        let slot = PhotoSlotView(
            index: index,
            content: content,
            onAdd: { endEditing(then: viewModel.addPhotoTapped) },
            onRemove: { endEditing { viewModel.removeImage(at: index) } }
        )

        if content == .add {
            slot.confirmationDialog(
                "Select Image Source",
                isPresented: $viewModel.isShowingImageSourceDialog,
                titleVisibility: .visible
            ) {
                imageSourceButtons
            }
        } else {
            slot
        }
    }

    @ViewBuilder
    private var imageSourceButtons: some View {
        Button("Photo Library") { viewModel.isShowingPhotosPicker = true }

        if viewModel.isCameraAvailable {
            Button("Camera") { viewModel.isShowingCamera = true }
        }

        Button("Cancel", role: .cancel) {}
    }

    private var formSection: some View {
        VStack(alignment: .leading, spacing: SellLayout.formSpacing) {
            titleField
            divider
            priceRow
            divider
            selectionRow(.category, placeholder: "Choose")
            divider
            selectionRow(.condition, placeholder: "Choose")
            divider
            selectionRow(.event, placeholder: "None", isOptional: true)
            divider
            descriptionField
        }
    }

    private var titleField: some View {
        VStack(alignment: .leading, spacing: SellLayout.fieldLabelSpacing) {
            fieldLabel("Title")

            TextField("", text: $viewModel.title)
                .font(Constants.Fonts.title2)
                .foregroundStyle(Constants.Colors.textPrimary)
                .overlay(alignment: .leading) {
                    if viewModel.title.isEmpty {
                        placeholder("What are you selling?", font: Constants.Fonts.title2)
                    }
                }
                .padding(.horizontal, SellLayout.fieldHorizontalPadding)
                .frame(height: SellLayout.fieldHeight)
                .background(Constants.Colors.wash, in: Capsule())
        }
    }

    private var priceRow: some View {
        HStack {
            fieldLabel("Price")

            Spacer()

            HStack {
                Text("$")
                    .font(Constants.Fonts.title2)
                    .foregroundStyle(Constants.Colors.textPrimary)

                TextField("", text: $viewModel.price)
                    .font(Constants.Fonts.title1)
                    .foregroundStyle(Constants.Colors.textPrimary)
                    .multilineTextAlignment(.trailing)
                    .keyboardType(.decimalPad)
                    .overlay(alignment: .trailing) {
                        if viewModel.price.isEmpty {
                            placeholder("0.00", font: Constants.Fonts.title1)
                        }
                    }
            }
            .padding(.horizontal, SellLayout.fieldHorizontalPadding)
            .padding(.vertical, SellLayout.pricePillVerticalPadding)
            .frame(width: SellLayout.pricePillWidth)
            .background(Constants.Colors.wash, in: Capsule())
        }
        .frame(height: SellLayout.fieldHeight)
    }

    private var descriptionField: some View {
        VStack(alignment: .leading, spacing: SellLayout.descriptionLabelSpacing) {
            fieldLabel("Description")

            ZStack(alignment: .topLeading) {
                TextEditor(text: $viewModel.description)
                    .font(Constants.Fonts.title2)
                    .foregroundStyle(Constants.Colors.textPrimary)
                    .scrollContentBackground(.hidden)
                    .padding(.horizontal, SellLayout.descriptionHorizontalPadding - SellLayout.textEditorInset.width)
                    .padding(.vertical, SellLayout.descriptionVerticalPadding - SellLayout.textEditorInset.height)

                if viewModel.description.isEmpty {
                    placeholder("Size, measurements, any flaws, where to pick up...", font: Constants.Fonts.title2)
                        .padding(.horizontal, SellLayout.descriptionHorizontalPadding)
                        .padding(.vertical, SellLayout.descriptionVerticalPadding)
                }
            }
            .frame(height: SellLayout.descriptionHeight)
            .background(Constants.Colors.wash, in: RoundedRectangle(cornerRadius: SellLayout.descriptionCornerRadius))
        }
    }

    private func selectionRow(_ field: ViewModel.SelectionField, placeholder: String, isOptional: Bool = false) -> some View {
        SellFormRow(
            label: field.rawValue,
            value: viewModel.selection(for: field),
            placeholder: placeholder,
            isOptional: isOptional,
            action: { endEditing { viewModel.activeSelectionField = field } }
        )
    }

    private func selectionSheet(for field: ViewModel.SelectionField) -> SelectionSheet {
        SelectionSheet(
            title: field.rawValue,
            options: viewModel.options(for: field),
            selection: viewModel.selection(for: field),
            height: selectionSheetHeights[field] ?? 0
        ) { viewModel.apply($0, to: field) }
    }

    private var selectionSheetSizer: some View {
        ZStack {
            ForEach(ViewModel.SelectionField.allCases) { field in
                selectionSheet(for: field)
                    .fixedSize(horizontal: false, vertical: true)
                    .background {
                        GeometryReader { proxy in
                            Color.clear
                                .onAppear { selectionSheetHeights[field] = proxy.size.height }
                                .onChange(of: proxy.size.height) { selectionSheetHeights[field] = $0 }
                        }
                    }
            }
        }
        .hidden()
    }

    private func fieldLabel(_ text: String) -> some View {
        Text(text)
            .font(Constants.Fonts.h3)
            .foregroundStyle(Constants.Colors.textPrimary)
    }

    private func placeholder(_ text: String, font: Font) -> some View {
        Text(text)
            .font(font)
            .foregroundStyle(Constants.Colors.mutedGray)
            .allowsHitTesting(false)
    }

    private var divider: some View {
        Rectangle()
            .fill(Constants.Colors.stroke)
            .frame(height: 1)
    }

    private var publishButton: some View {
        Button {
            UIApplication.shared.endEditing()
            Task { await viewModel.publish() }
        } label: {
            ZStack {
                if viewModel.isPublishing {
                    ProgressView()
                        .tint(Constants.Colors.white)
                } else {
                    Text("Publish")
                }
            }
            .frame(width: SellLayout.publishButtonWidth, height: SellLayout.publishButtonHeight)
        }
        .buttonStyle(.purpleCapsule)
        .disabled(!viewModel.canPublish)
        .frame(maxWidth: .infinity)
    }

    /// Commits any in-progress title, price or description edit before `action`
    private func endEditing(then action: () -> Void) {
        UIApplication.shared.endEditing()
        action()
    }

    private func pushPendingProductDetails() {
        guard let post = viewModel.consumePendingNavigation() else { return }
        router.push(.productDetails(post))
    }
}

#Preview {
    SellView()
        .environmentObject(Router())
}

