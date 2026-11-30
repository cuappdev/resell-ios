//
//  HomeViewModel.swift
//  Resell
//
//  Created by Richie Sun on 9/12/24.
//

import SwiftUI
import Kingfisher

@MainActor
class HomeViewModel: ObservableObject {

    // MARK: - Properties
    private var mainViewModel: MainViewModel?
    
    static let shared = HomeViewModel()
    
    private var searchViewModel = SearchViewModel.shared

    private init() {
        configureImageCache()
        
        NotificationCenter.default.addObserver(
            forName: Constants.Notifications.NewListingCreated,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                self?.getAllPosts(forceRefresh: true)
            }
        }
    }

    func configure(mainViewModel: MainViewModel) {
        self.mainViewModel = mainViewModel
    }

    @Published var isLoading: Bool = false
    @Published var filteredItems: [Post] = []
    /// True when the home feed is currently showing results from an applied
    /// filter sheet (as opposed to the default "Recent" feed or a category
    /// chip). While it is, `FiltersViewModel` loads the feed's later pages.
    @Published var isFilteredFeed: Bool = false
    @Published var cardsLoaded: Bool = false
    @Published var selectedFilter: [String] = ["Recent"] {
        didSet {
            if isShowingRecentFeed {
                filteredItems = allItems
            } else {
                filterPosts()
            }
        }
    }

    /// True while the feed shows the unfiltered "Recent" posts, the only feed that
    /// `fetchMoreItems()` extends. Category chips load all their posts at once.
    var isShowingRecentFeed: Bool {
        selectedFilter == ["Recent"] && !isFilteredFeed
    }
    
    @Published var savedItems: [Post] = []
    /// True once `getSavedPosts()` has returned at least once. Until then a post's
    /// absence from `savedItems` means "unknown", not "not saved".
    @Published private var hasLoadedSavedItems: Bool = false

    private var allItems: [Post] = []
    private var page = 1
    private var hasMorePages = true
    /// True while the next page of the unfiltered feed is loading.
    @Published private(set) var isFetchingMore = false
    
    // MARK: - Caching Properties
    private var hasLoadedInitialData = false
    private var lastFetchTime: Date?
    private var lastSavedFetchTime: Date?
    private let cacheValidityDuration: TimeInterval = 180 // 3 minutes for home feed

    @AppStorage("blockedUsers") private var blockedUsersStorage: String = "[]"

    // MARK: - Functions
    
    private func configureImageCache() {
        let cache = ImageCache.default
        
        cache.memoryStorage.config.totalCostLimit = 150 * 1024 * 1024 // 150 MB
        
        cache.diskStorage.config.sizeLimit = 500 * 1024 * 1024 // 500 MB
        
        cache.memoryStorage.config.expiration = .seconds(600) // 10 minutes
        
        cache.diskStorage.config.expiration = .days(7)
        
        ImageDownloader.default.downloadTimeout = 15.0
        KingfisherManager.shared.downloader.downloadTimeout = 15.0
        
    }

    func getAllPosts(forceRefresh: Bool = false) {
        if !forceRefresh && shouldUseCachedData() {
            NetworkManager.shared.logger.debug("Using cached posts data")
            return
        }
        
        isLoading = true
        page = 1
        hasMorePages = true
        
        Task {
            defer {
                Task { @MainActor in
                    isLoading = false
                }
            }
            
            do {
                let postsResponse = try await NetworkManager.shared.getAllPosts()
                
                allItems = Post.sortPostsByDate(postsResponse.posts)
                if !isFilteredFeed {
                    filteredItems = allItems
                }

                // Update cache state
                hasLoadedInitialData = true
                lastFetchTime = Date()
            } catch {
                // TODO: Add proper error handling
                NetworkManager.shared.logger.error("Error in HomeViewModel.getAllPosts: \(error)")
                isLoading = false
            }
        }
    }

    func fetchMoreItems() {
        guard !isFetchingMore && hasMorePages else {
            return
        }
        
        isFetchingMore = true
        page += 1
        
        Task {
            defer {
                Task { @MainActor in
                    isFetchingMore = false
                }
            }
            
            do {
                let postsResponse = try await NetworkManager.shared.getAllPosts(page: page)
                let newPosts = Post.sortPostsByDate(postsResponse.posts)
                
                if newPosts.isEmpty {
                    hasMorePages = false
                    return
                }
                
                CachedImageView.prefetchCoverImages(for: newPosts)
                allItems.append(contentsOf: newPosts)
                
                if isShowingRecentFeed {
                    filteredItems = allItems
                }
                
            } catch {
                NetworkManager.shared.logger.error("Error in HomeViewModel.fetchMoreItems: \(error)")
                page -= 1 // Revert page increment on error
            }
        }
    }

    func getSavedPosts(forceRefresh: Bool = false) async  {
        if !forceRefresh{
            if let lastFetch = lastSavedFetchTime,
               Date().timeIntervalSince(lastFetch) < cacheValidityDuration,
               !savedItems.isEmpty {
                return
            }
        }
        
        isLoading = true

        defer { Task { @MainActor in isLoading = false } }

        do {
            let postsResponse = try await NetworkManager.shared.getSavedPosts()
            savedItems = Post.sortPostsByDate(postsResponse.posts)
            lastSavedFetchTime = Date()
            hasLoadedSavedItems = true
        } catch {
            NetworkManager.shared.logger.error("Error in HomeViewModel.getSavedPosts: \(error)")
        }
    }
    
    func toggleLocalSaveStatus(for post: Post, isSaving: Bool) async {
        let prevSavedItems = self.savedItems
    
        if isSaving {
            if !savedItems.contains(where: { $0.id == post.id }) {
                savedItems.insert(post, at: 0)
            }
        } else {
            savedItems.removeAll(where: { $0.id == post.id })
        }
        
        do {
            let postsResponse = try await NetworkManager.shared.getSavedPosts()
            self.savedItems = Post.sortPostsByDate(postsResponse.posts)
            self.lastSavedFetchTime = Date()
        } catch {
            print("Network failed, rolling back local state...")
            self.savedItems = prevSavedItems
            NetworkManager.shared.logger.error("Sync failed: \(error)")
        }
    }

    /// What `savedItems` already says about `post`: `true` if it's there, `false`
    /// once saved posts have loaded without it, and `nil` before then, when its
    /// absence proves nothing.
    func knownSavedState(for post: Post) -> Bool? {
        if savedItems.contains(where: { $0.id == post.id }) {
            return true
        }
        return hasLoadedSavedItems ? false : nil
    }

    /// Whether `post` is saved. Once `savedItems` has loaded it holds every saved
    /// post, so absence is an answer; only before that does this ask the backend,
    /// otherwise scrolling a feed would fire one request per cell.
    func isPostSaved(_ post: Post) async -> Bool {
        if let knownState = knownSavedState(for: post) {
            return knownState
        }

        do {
            return try await NetworkManager.shared.postIsSaved(id: post.id).isSaved
        } catch {
            NetworkManager.shared.logger.error("Error in HomeViewModel.isPostSaved: \(error)")
            return false
        }
    }

    /// Saves or unsaves `post` on the backend, then brings `savedItems` in line.
    /// Returns whether the change went through, so a bookmark that was flipped
    /// optimistically knows to roll back.
    func setSaved(_ isSaved: Bool, for post: Post) async -> Bool {
        do {
            if isSaved {
                _ = try await NetworkManager.shared.savePostByID(id: post.id)
            } else {
                _ = try await NetworkManager.shared.unsavePostByID(id: post.id)
            }
        } catch {
            NetworkManager.shared.logger.error("Error in HomeViewModel.setSaved: \(error)")
            return false
        }
        await toggleLocalSaveStatus(for: post, isSaving: isSaved)
        return true
    }

    /// Clear any applied filter-sheet results and return the home feed to the
    /// default "Recent" state. Explicitly resets `filteredItems` to the full
    /// cached `allItems` rather than depending on `selectedFilter`'s `didSet`.
    func clearFilters() {
        isFilteredFeed = false
        selectedFilter = ["Recent"]
        filteredItems = allItems
    }

    func filterPosts() {
        Task {
            isLoading = true
            
            defer {
                Task { @MainActor in
                    isLoading = false
                }
            }
            
            do {
                let postsResponse = try await NetworkManager.shared.getFilteredPostsByCategory(for: selectedFilter)
                filteredItems = postsResponse.posts
            } catch {
                NetworkManager.shared.logger.error("Error in HomeViewModel.filterPosts: \(error)")
            }
            await MainActor.run {
                isLoading = false
            }
        }
    }

    func getBlockedUsers() {
        Task {
            do {
                if let userID = GoogleAuthManager.shared.user?.firebaseUid {
                    let blockedUsers = try await NetworkManager.shared.getBlockedUsers(id: userID).users.map { $0.firebaseUid }
                    if let jsonData = try? JSONEncoder().encode(blockedUsers),
                       let jsonString = String(data: jsonData, encoding: .utf8) {
                        blockedUsersStorage = jsonString
                    }
                } else {
                    GoogleAuthManager.shared.logger.error("Error in \(#file) \(#function): User id not available.")
                }

            } catch {
                NetworkManager.shared.logger.error("Error in \(#file) \(#function): \(error)")
            }
        }
    }
    
    func clearCache() {
        hasLoadedInitialData = false
        lastFetchTime = nil
        lastSavedFetchTime = nil
        allItems = []
        filteredItems = []
        savedItems = []
        page = 1
        hasMorePages = true
        
        ImageCache.default.clearMemoryCache()
    }
    
    func cleanupMemory() {
        ImageCache.default.clearMemoryCache()
    }
    
    // MARK: - Private Methods
    
    private func shouldUseCachedData() -> Bool {
        guard hasLoadedInitialData else { return false }
        guard let lastFetch = lastFetchTime else { return false }
        
        let timeSinceLastFetch = Date().timeIntervalSince(lastFetch)
        return timeSinceLastFetch < cacheValidityDuration && !allItems.isEmpty
    }
    
    private func getMemoryUsage() -> Double {
        var info = mach_task_basic_info()
        var count = mach_msg_type_number_t(MemoryLayout<mach_task_basic_info>.size)/4
        
        let kerr: kern_return_t = withUnsafeMutablePointer(to: &info) {
            $0.withMemoryRebound(to: integer_t.self, capacity: 1) {
                task_info(mach_task_self_, task_flavor_t(MACH_TASK_BASIC_INFO), $0, &count)
            }
        }
        
        if kerr == KERN_SUCCESS {
            let usedMemory = Double(info.resident_size) / 1024.0 / 1024.0 // Convert to MB
            return usedMemory
        }
        return 0
    }
}
