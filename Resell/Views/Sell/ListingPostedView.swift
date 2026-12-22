//
//  ListingPostedView.swift
//  Resell
//
//  Created by Adelynn Wu on 11/11/26.
//

import SwiftUI

struct ListingPostedView: View {

    // MARK: - Properties

    let listing: SellView.ViewModel.PublishedListing
    /// Shows a spinner on "View Listing" while the full post loads.
    let isOpeningListing: Bool
    @Binding var isShowingOpenListingError: Bool
    let onViewListing: () -> Void
    let onSellSomethingElse: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var stage: EntranceStage = .hidden

    /// Each step of the entrance sequence; later elements appear once `stage` reaches them.
    private enum EntranceStage: Int, Comparable {
        case hidden, bag, checkmark, celebration, text, card, buttons

        static func < (lhs: Self, rhs: Self) -> Bool { lhs.rawValue < rhs.rawValue }
    }

    /// Native size of the `resell-bag`, and where the checkmark sits inside it.
    private enum BagLayout {
        static let size = CGSize(width: 102, height: 133)
        static let checkmarkSize = CGSize(width: 47, height: 36)
        static let checkmarkCenter = CGPoint(x: 51.14, y: 80.71)
    }

    /// Native sizes of the burst artwork centered behind the bag.
    private enum CelebrationLayout {
        static let orangeRingSize = CGSize(width: 152, height: 155)
        static let purpleRingSize = CGSize(width: 206, height: 210)
        static let confettiSize = CGSize(width: 193, height: 220)
    }

    private let cardWidth: CGFloat = 220
    private let cardCornerRadius: CGFloat = 16

    // MARK: - UI

    var body: some View {
        VStack(spacing: 0) {
            GeometryReader { space in
                let compact = space.size.height < 600
                let bagScale: CGFloat = compact ? 0.75 : 1

                ScrollView {
                    VStack(spacing: compact ? Constants.Spacing.spacing16 : Constants.Spacing.spacing36) {
                        bagWithCheckmark
                            .scaleEffect(bagScale)
                            .frame(height: BagLayout.size.height * bagScale)
                        postedText
                        listingCard(imageHeight: compact ? 144 : 200)
                    }
                    .padding(.vertical, compact ? 32 : 48)
                    .frame(maxWidth: .infinity, minHeight: space.size.height)
                }
                .scrollBounceBehavior(.basedOnSize)
            }
            actionButtons
        }
        .padding(.horizontal, Constants.Spacing.horizontalPadding)
        .padding(.bottom, Constants.Spacing.spacing16)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            Image("animation-background")
                .resizable()
                .ignoresSafeArea()
        }
        .task { await playEntranceAnimation() }
        .alert("Couldn't open your listing", isPresented: $isShowingOpenListingError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Your listing is posted. Check your connection and try again.")
        }
    }

    private var bagWithCheckmark: some View {
        ZStack(alignment: .topLeading) {
            Image("resell-bag")
                .resizable()
                .frame(width: BagLayout.size.width, height: BagLayout.size.height)

            CheckmarkShape()
                .trim(from: 0, to: stage >= .checkmark ? 1 : 0)
                .stroke(checkmarkGradient, style: StrokeStyle(lineWidth: 8.75, lineCap: .round, lineJoin: .round))
                .frame(width: BagLayout.checkmarkSize.width, height: BagLayout.checkmarkSize.height)
                .position(BagLayout.checkmarkCenter)
        }
        .frame(width: BagLayout.size.width, height: BagLayout.size.height)
        .scaleEffect(stage >= .bag ? 1 : 0.2)
        .opacity(stage >= .bag ? 1 : 0)
        .background { celebrationBurst }
    }

    private var celebrationBurst: some View {
        let isTriggered = stage >= .celebration && !reduceMotion

        return ZStack {
            Image("purple-ring")
                .resizable()
                .frame(width: CelebrationLayout.purpleRingSize.width, height: CelebrationLayout.purpleRingSize.height)
                .burst(isTriggered: isTriggered, fromScale: 0.5, toScale: 1.2, delay: 0.05)

            Image("orange-ring")
                .resizable()
                .frame(width: CelebrationLayout.orangeRingSize.width, height: CelebrationLayout.orangeRingSize.height)
                .burst(isTriggered: isTriggered, fromScale: 0.6, toScale: 1.15)

            Image("confetti")
                .resizable()
                .frame(width: CelebrationLayout.confettiSize.width, height: CelebrationLayout.confettiSize.height)
                .burst(isTriggered: isTriggered, fromScale: 0.4, toScale: 1.25)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    /// Matches the vertical gradient baked into the `checkmark-no-circle` asset.
    private var checkmarkGradient: LinearGradient {
        LinearGradient(
            stops: [
                .init(color: Constants.Colors.resellGradientPurple, location: 0),
                .init(color: Constants.Colors.resellGradientPink, location: 0.55),
                .init(color: Constants.Colors.resellGradientOrange, location: 1),
            ],
            startPoint: UnitPoint(x: 0.5, y: -1.743),
            endPoint: UnitPoint(x: 0.5, y: 1.916)
        )
    }

    private var postedText: some View {
        VStack(spacing: Constants.Spacing.spacing8) {
            Text("Listing Posted!")
                .font(Constants.Fonts.h4)
                .foregroundStyle(Constants.Colors.textPrimary)

            Text("Your \(listing.title) is live for \(listing.formattedPrice)")
                .font(Constants.Fonts.body2)
                .foregroundStyle(Constants.Colors.secondaryGray)
                .multilineTextAlignment(.center)
        }
        .popIn(isVisible: stage >= .text)
    }

    private func listingCard(imageHeight: CGFloat) -> some View {
        VStack(spacing: 0) {
            listingCardImage
                .frame(width: cardWidth, height: imageHeight)
                .clipped()

            VStack(alignment: .leading, spacing: 4) {
                Text(listing.title)
                    .font(Constants.Fonts.title1)
                    .foregroundStyle(Constants.Colors.textPrimary)
                    .lineLimit(1)

                Text(listing.formattedPrice)
                    .font(Constants.Fonts.body2)
                    .foregroundStyle(Constants.Colors.textPrimary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(Constants.Spacing.spacing12)
            .background(Constants.Colors.surface)
        }
        .frame(width: cardWidth)
        .clipShape(RoundedRectangle(cornerRadius: cardCornerRadius))
        .shadow(color: Constants.Colors.black.opacity(0.1), radius: 12, y: 4)
        .popIn(isVisible: stage >= .card)
    }

    @ViewBuilder
    private var listingCardImage: some View {
        if let coverImage = listing.coverImage {
            Image(uiImage: coverImage)
                .resizable()
                .scaledToFill()
        } else {
            Constants.Colors.wash
        }
    }

    private var actionButtons: some View {
        VStack(spacing: Constants.Spacing.spacing12) {
            Button(action: onViewListing) {
                ZStack {
                    if isOpeningListing {
                        ProgressView()
                            .tint(Constants.Colors.white)
                    } else {
                        Text("View Listing")
                    }
                }
                .font(Constants.Fonts.title1)
                .foregroundStyle(Constants.Colors.white)
                .frame(maxWidth: 200, minHeight: 48)
                .background(Constants.Colors.resellPurple)
                .clipShape(RoundedRectangle(cornerRadius: 30))
            }
            .buttonStyle(.plain)

            Button(action: onSellSomethingElse) {
                Text("Sell something else")
                    .font(Constants.Fonts.subtitle3)
                    .foregroundStyle(Constants.Colors.captionTextPurple)
                    .frame(maxWidth: .infinity, minHeight: 44)
            }
            .buttonStyle(.plain)
        }
        .popIn(isVisible: stage >= .buttons)
    }

    // MARK: - Animation

    private func playEntranceAnimation() async {
        guard !reduceMotion else {
            stage = .buttons
            return
        }

        let steps: [(stage: EntranceStage, animation: Animation, delay: Duration)] = [
            (.bag, .spring(response: 0.5, dampingFraction: 0.55), .milliseconds(150)),
            (.checkmark, .easeOut(duration: 0.45), .milliseconds(450)),
            (.celebration, .default, .milliseconds(400)),
            (.text, .spring(response: 0.45, dampingFraction: 0.75), .milliseconds(250)),
            (.card, .spring(response: 0.45, dampingFraction: 0.75), .milliseconds(150)),
            (.buttons, .spring(response: 0.45, dampingFraction: 0.75), .milliseconds(150)),
        ]

        for step in steps {
            try? await Task.sleep(for: step.delay)
            guard !Task.isCancelled else { return }
            withAnimation(step.animation) { stage = step.stage }
        }
    }
}

/// The `checkmark-no-circle` image as a path, so it can be drawn on with `trim`.
private struct CheckmarkShape: Shape {

    func path(in rect: CGRect) -> Path {
        // Points from the asset's 47×36 viewBox, normalized to the rect.
        let viewBox = CGSize(width: 47, height: 36)
        func point(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: rect.minX + x / viewBox.width * rect.width,
                    y: rect.minY + y / viewBox.height * rect.height)
        }

        var path = Path()
        path.move(to: point(4.375, 18.3083))
        path.addLine(to: point(16.875, 30.975))
        path.addLine(to: point(41.875, 4.375))
        return path
    }
}

/// Animated values for one `burst` of the animation
private struct BurstFrame {
    var scale: CGFloat = 0
    var opacity: Double = 0
}

/// Plays once when `isTriggered` turns true: pops in from `fromScale`, then keeps
/// expanding toward `toScale` while fading out quickly. Uses keyframes on iOS 17+,
/// and two chained `withAnimation` steps on earlier versions.
private struct BurstModifier: ViewModifier {

    // MARK: - Properties

    let isTriggered: Bool
    let fromScale: CGFloat
    let toScale: CGFloat
    let delay: TimeInterval

    @State private var isKeyframeTriggered = false
    @State private var fallbackPhase: FallbackPhase = .hidden

    private enum FallbackPhase {
        case hidden, popped, faded
    }

    private let popDuration: TimeInterval = 0.2
    private let fadeDuration: TimeInterval = 0.35

    // MARK: - UI

    func body(content: Content) -> some View {
        Group {
            if #available(iOS 17, *) {
                keyframeBurst(content)
            } else {
                fallbackBurst(content)
            }
        }
        .onChange(of: isTriggered) { isTriggered in
            guard isTriggered else { return }
            Task { await playBurst() }
        }
    }

    @available(iOS 17, *)
    private func keyframeBurst(_ content: Content) -> some View {
        content.keyframeAnimator(initialValue: BurstFrame(scale: fromScale), trigger: isKeyframeTriggered) { content, frame in
            content
                .scaleEffect(frame.scale)
                .opacity(frame.opacity)
        } keyframes: { _ in
            KeyframeTrack(\.scale) {
                SpringKeyframe(1, duration: popDuration, spring: .snappy)
                LinearKeyframe(toScale, duration: fadeDuration)
            }
            KeyframeTrack(\.opacity) {
                LinearKeyframe(1, duration: 0.08)
                LinearKeyframe(1, duration: popDuration - 0.08)
                LinearKeyframe(0, duration: fadeDuration - 0.05)
            }
        }
    }

    private func fallbackBurst(_ content: Content) -> some View {
        content
            .scaleEffect(fallbackScale)
            .opacity(fallbackPhase == .popped ? 1 : 0)
    }

    private var fallbackScale: CGFloat {
        switch fallbackPhase {
        case .hidden: fromScale
        case .popped: 1
        case .faded: toScale
        }
    }

    // MARK: - Animation

    @MainActor
    private func playBurst() async {
        if delay > 0 {
            try? await Task.sleep(for: .seconds(delay))
        }

        if #available(iOS 17, *) {
            isKeyframeTriggered = true
            return
        }

        withAnimation(.spring(response: popDuration, dampingFraction: 0.8)) { fallbackPhase = .popped }

        try? await Task.sleep(for: .seconds(popDuration))
        withAnimation(.easeOut(duration: fadeDuration)) { fallbackPhase = .faded }
    }
}

private extension View {

    func burst(isTriggered: Bool, fromScale: CGFloat, toScale: CGFloat, delay: TimeInterval = 0) -> some View {
        modifier(BurstModifier(isTriggered: isTriggered, fromScale: fromScale, toScale: toScale, delay: delay))
    }

    /// Fades and lifts content into place when `isVisible` becomes true.
    func popIn(isVisible: Bool) -> some View {
        self
            .opacity(isVisible ? 1 : 0)
            .scaleEffect(isVisible ? 1 : 0.9)
            .offset(y: isVisible ? 0 : 16)
    }
}
