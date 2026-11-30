//
//  CachedImageView.swift
//  Resell
//
//  Created by Richie Sun on 11/4/24.
//

import Kingfisher
import SwiftUI

/// A reusable view that displays an image from a URL with caching support using Kingfisher.
struct CachedImageView: View {
    
    @Binding var isImageLoaded: Bool
    @Binding var aspectRatio: CGFloat?
    let imageURL: URL?

    init(
        isImageLoaded: Binding<Bool>,
        imageURL: URL?,
        aspectRatio: Binding<CGFloat?> = .constant(nil)
    ) {
        self._isImageLoaded = isImageLoaded
        self._aspectRatio = aspectRatio
        self.imageURL = imageURL
    }
    
    /// Downsamples to twice a gallery cell's width, so cells decode a small bitmap instead
    /// of the full-size upload. Prefetching uses the same processor so its cache key matches.
    private static let downsampler: DownsamplingImageProcessor = {
        let cellWidth = (UIScreen.main.bounds.width - 68) / 2
        return DownsamplingImageProcessor(size: CGSize(width: cellWidth * 2, height: cellWidth * 2))
    }()

    var body: some View {
        KFImage(imageURL)
            .placeholder {
                ShimmerView()
            }
            .setProcessor(Self.downsampler)
            .cacheOriginalImage()
            .fade(duration: 0.2)
            .onSuccess { result in
                isImageLoaded = true
                if result.image.size.width > 0 {
                    aspectRatio = result.image.size.height / result.image.size.width
                }
            }
            .onFailure { _ in
                isImageLoaded = false
            }
            .resizable()
            .aspectRatio(contentMode: .fill)
    }
}

// MARK: - Prefetching

extension CachedImageView {

    /// Downloads and downsamples the cover image of each post into the shared cache ahead of
    /// time, so cells for a freshly loaded page show their image as soon as they scroll in.
    ///
    /// Only the first image of each post is fetched, matching what the gallery shows.
    static func prefetchCoverImages(for posts: [Post]) {
        let urls = posts.compactMap { $0.images.first.flatMap(URL.init(string:)) }
        guard !urls.isEmpty else { return }

        ImagePrefetcher(
            urls: urls,
            options: [.processor(downsampler), .cacheOriginalImage]
        ).start()
    }
}
