//
//  NewListingViewModel.swift
//  Resell
//
//  Created by Richie Sun on 10/16/24.
//

import PhotosUI
import SwiftUI

@MainActor
class NewListingViewModel: ObservableObject {
    
    // MARK: - Properties

    /// Most photos a single listing can hold.
    static let maxImages = 9

    @Published var didShowImageSourceDialog: Bool = false
    @Published var didShowCamera: Bool = false
    @Published var didShowPhotosPicker: Bool = false
    @Published var isLoading: Bool = false
    @Published var selectedImages: [UIImage] = []
    @Published var selectedItems: [PhotosPickerItem] = []
    @Published var didShowPriceInput: Bool = false
    @Published var descriptionText: String = ""
    @Published var priceText: String = ""
    @Published var selectedFilter: String = "Clothing"
    @Published var selectedCondition: String = "Gently Used"
    /// Event the listing will be tagged with, if any.
    @Published var selectedEvent: EventSpace?
    @Published var titleText: String = ""
    /// Set after a successful publish; drives the `ListingPostedView` cover.
    @Published var publishedListing: PublishedListing?

    /// Snapshot of a just-published listing, captured before the form is cleared.
    struct PublishedListing: Identifiable {
        let id = UUID()
        let title: String
        let price: Double
        let coverImage: UIImage?
        /// Full post for `ProductDetailsView`; `nil` if it couldn't be fetched.
        let post: Post?

        var formattedPrice: String {
            price.formatted(.currency(code: "USD").precision(.fractionLength(0...2)))
        }
    }

    private var postPendingNavigation: Post?

    /// How many more photos can be added before reaching `maxImages`.
    var remainingImageSlots: Int {
        max(0, Self.maxImages - selectedImages.count)
    }

    // MARK: - Functions

    func checkInputIsValid() -> Bool {
        return !(descriptionText.cleaned().isEmpty || priceText.cleaned().isEmpty || titleText.cleaned().isEmpty)
    }

    /// Appends the picked photos (up to the remaining slots) to `selectedImages`,
    /// then clears the picker selection so the same photos can be picked again.
    func updateListingImages(newItems: [PhotosPickerItem]) async {
        guard !newItems.isEmpty, remainingImageSlots > 0 else {
            selectedItems = []
            return
        }

        let itemsToLoad = Array(newItems.prefix(remainingImageSlots))
        var newImages: [UIImage] = []

        for item in itemsToLoad {
            do {
                if let data = try await item.loadTransferable(type: Data.self),
                   let image = UIImage(data: data) {
                    newImages.append(image)
                }
            } catch {
                NetworkManager.shared.logger.error("Error in NewListingViewModel.updateListingImages: \(error)")
            }
        }

        selectedImages.append(contentsOf: newImages)
        selectedItems = []
    }

    func removeImage(at index: Int) {
        guard selectedImages.indices.contains(index) else { return }
        selectedImages.remove(at: index)
    }

    /// Selects `event`, or clears the selection if it is already selected.
    func toggleEvent(_ event: EventSpace) {
        selectedEvent = selectedEvent == event ? nil : event
    }

    /// Uploads the listing. On success, `publishedListing` is set so the
    /// `ListingPostedView` celebration can be presented.
    func createNewListing() {
        isLoading = true

        Task {
            defer { Task { @MainActor in withAnimation { isLoading = false } } }

            do {
                guard let user = GoogleAuthManager.shared.user else {
                    GoogleAuthManager.shared.logger.error("Error in \(#file) \(#function): User not available.")
                    clear()
                    return
                }

                let imagesToProcess = selectedImages
                let imagesBase64: [String] = await Task.detached {
                    imagesToProcess.map { image in
                        image.resizedToMaxDimension(512).toBase64() ?? ""
                    }
                }.value

                let postBody = PostBody(title: titleText, description: descriptionText, categories: [selectedFilter], condition: selectedCondition, original_price: Double(priceText) ?? 0, imagesBase64: imagesBase64, userId: user.firebaseUid, eventTags: selectedEvent.map { [$0.tag] })

                let response = try await NetworkManager.shared.createPost(postBody: postBody)
                let createdPost = await fetchCreatedPost(id: response.post.id)

                NotificationCenter.default.post(name: Constants.Notifications.NewListingCreated, object: nil)

                let listing = PublishedListing(
                    title: response.post.title,
                    price: response.post.originalPrice,
                    coverImage: imagesToProcess.first,
                    post: createdPost
                )
                clear()
                publishedListing = listing
            } catch {
                NetworkManager.shared.logger.error("Error in NewListingViewModel.createNewListing: \(error)")
                clear()
            }
        }
    }

    /// Dismisses the posted screen and queues the new listing's details page,
    /// which the presenting view pushes once the dismissal finishes.
    func viewPublishedListing() {
        postPendingNavigation = publishedListing?.post
        publishedListing = nil
    }

    func dismissPublishedListing() {
        publishedListing = nil
    }

    /// Returns and clears the post queued by `viewPublishedListing()`.
    func consumePendingNavigation() -> Post? {
        defer { postPendingNavigation = nil }
        return postPendingNavigation
    }

    func clear() {
        didShowImageSourceDialog = false
        didShowCamera = false
        didShowPhotosPicker = false
        selectedImages = []
        selectedItems = []
        didShowPriceInput = false
        titleText = ""
        descriptionText = ""
        priceText = ""
        selectedFilter = "Clothing"
        selectedCondition = "Gently Used"
        selectedEvent = nil
        isLoading = false
    }

    // MARK: - Private Methods

    /// The create endpoint returns a slimmer `Listing`, so the full `Post` that
    /// `ProductDetailsView` needs is fetched separately.
    private func fetchCreatedPost(id: String) async -> Post? {
        do {
            return try await NetworkManager.shared.getPostByID(id: id).post
        } catch {
            NetworkManager.shared.logger.error("Error in NewListingViewModel.fetchCreatedPost: \(error)")
            return nil
        }
    }
}
