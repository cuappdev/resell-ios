//
//  Constants.swift
//  Resell
//
//  Created by Richie Sun on 9/9/24.
//

import SwiftUI

struct Constants {

    /// Colors used in Resell's design system
    enum Colors {

        // Fixed colors: identical in light and dark mode. Use these only for content that sits
        // on a photo, a scrim, or `resellPurple` (e.g. white button labels, black image overlays).
        static let black = Color(r: 0, g: 0, b: 0)
        static let white = Color(r: 255, g: 255, b: 255)
        static let resellPurple = Color(r: 158, g: 112, b: 246)
        static let errorRed = Color(r: 242, g: 0, b: 0)
        static let shadow = Color(r: 0, g: 0, b: 0, opacity: 25/100)
        static let tint = Color(r: 0, g: 0, b: 0, opacity: 20/100)

        // Role colors: adapt to the current color scheme.
        /// Primary text and icons.
        static let textPrimary = Color(light: black, dark: white)
        /// Page background. Uses the system color so it lifts to dark gray inside sheets and
        /// popovers (the "elevated" level) instead of drawing a black slab on a gray sheet.
        static let background = Color(uiColor: .systemBackground)
        /// Raised containers drawn over `background`: sheets, popups, cards, panels.
        static let surface = Color(light: white, dark: Color(r: 28, g: 28, b: 30))
        /// A surface's content color when it must contrast with `textPrimary`, e.g. a filled
        /// black-in-light-mode pill whose label inverts.
        static let inverseText = Color(light: white, dark: black)

        static let inactiveGray = Color(light: Color(r: 190, g: 190, b: 190), dark: Color(r: 99, g: 99, b: 102))
        static let lightPurpleWash = Color(light: Color(r: 247, g: 242, b: 255), dark: Color(r: 44, g: 34, b: 66))
        static let mediumGray = Color(light: Color(r: 103, g: 103, b: 103), dark: Color(r: 152, g: 152, b: 157))
        static let mutedGray = Color(light: Color(r: 112, g: 112, b: 112), dark: Color(r: 142, g: 142, b: 147))
        static let purpleWash = Color(light: Color(r: 250, g: 247, b: 255), dark: Color(r: 36, g: 28, b: 54))
        static let tertiaryGray = Color(light: Color(r: 45, g: 45, b: 45), dark: Color(r: 210, g: 210, b: 215))
        static let secondaryGray = Color(light: Color(r: 77, g: 77, b: 77), dark: Color(r: 174, g: 174, b: 178))
        static let stroke = Color(light: Color(r: 214, g: 214, b: 214), dark: Color(r: 58, g: 58, b: 60))
        static let wash = Color(light: Color(r: 244, g: 244, b: 244), dark: Color(r: 44, g: 44, b: 46))
        static let captionTextPurple = Color(light: Color(r: 94, g: 59, b: 201), dark: Color(r: 190, g: 160, b: 255))

        // filter colors
        static let filterGray = Color(light: Color(r: 214, g: 214, b: 214), dark: Color(r: 72, g: 72, b: 74))
        static let filterPink = Color(r: 202, g: 149, b: 163)
        static let filterGreen = Color(r: 49, g: 96, b: 84)
        static let filterLightGreen = Color(r: 164, g: 183, b: 171)
        static let filterBlue = Color(r: 115, g: 162, b: 171)

        // Tab bar
        static let tabBarInactive = Color(r: 158, g: 158, b: 163)
        static let tabBarSelection = Color(
            light: Color(r: 121, g: 86, b: 61, opacity: 16/100),
            dark: Color(r: 255, g: 255, b: 255, opacity: 14/100)
        )
        static let tabBarShadow = Color(
            light: Color(r: 0, g: 0, b: 0, opacity: 12/100),
            dark: Color(r: 0, g: 0, b: 0, opacity: 50/100)
        )
        /// Grays the tab bar's glass to Figma's body tone.
        static let tabBarGlassTint = Color(
            light: Color(r: 0, g: 0, b: 0, opacity: 6/100),
            dark: Color(r: 255, g: 255, b: 255, opacity: 8/100)
        )
        /// Keeps busy content behind the tab bar from showing through its icons.
        static let tabBarGlassBacking = Color(
            light: Color(r: 255, g: 255, b: 255, opacity: 70/100),
            dark: Color(r: 0, g: 0, b: 0, opacity: 60/100)
        )
        /// Dims the screen behind a popup.
        static let scrim = Color(
            light: Color(r: 0, g: 0, b: 0, opacity: 15/100),
            dark: Color(r: 0, g: 0, b: 0, opacity: 55/100)
        )
        /// Hairline border around floating glass and panels.
        static let hairline = Color(
            light: Color(r: 0, g: 0, b: 0, opacity: 6/100),
            dark: Color(r: 255, g: 255, b: 255, opacity: 12/100)
        )

        /// Stops of the purple → pink → orange gradient used in the Resell bag artwork.
        static let resellGradientPurple = Color(red: 164/255, green: 98/255, blue: 230/255)
        static let resellGradientPink = Color(red: 209/255, green: 111/255, blue: 192/255)
        static let resellGradientOrange = Color(red: 224/255, green: 160/255, blue: 99/255)

        // Gradients
        static let resellGradient = LinearGradient(stops: [
            .init(color: Color(red: 173/255, green: 104/255, blue: 227/255), location: 0.0),
            .init(color: Color(red: 222/255, green: 108/255, blue: 211/255), location: 0.5),
            .init(color: Color(red: 223/255, green: 152/255, blue: 86/255), location: 1.0)
        ], startPoint: .leading, endPoint: .trailing)
        static let resellBlurGradient1 = LinearGradient(stops: [
            .init(color: Color(red: 255/255, green: 19/255, blue: 231/255), location: 0.0),
            .init(color: Color(red: 255/255, green: 122/255, blue: 0/255), location: 1.0),
        ], startPoint: .bottom, endPoint: .top)
        static let resellBlurGradient2 = LinearGradient(stops: [
            .init(color: Color(red: 173/255, green: 104/255, blue: 227/255), location: 0.0),
            .init(color: Color(red: 223/255, green: 152/255, blue: 86/255), location: 1.0)
        ], startPoint: .leading, endPoint: .trailing)
        static let tabBarActiveGradient = LinearGradient(stops: [
            .init(color: Color(red: 164/255, green: 98/255, blue: 230/255), location: 0.0),
            .init(color: Color(red: 209/255, green: 111/255, blue: 192/255), location: 0.5),
            .init(color: Color(red: 224/255, green: 160/255, blue: 99/255), location: 1.0)
        ], startPoint: .topLeading, endPoint: .bottomTrailing)

    }

    /// Typography used in Resell's design system
    enum Fonts {
        // Resell logo
        static let resellLogo = Font.custom("ReemKufi-Regular", size: 48)
        static let resellHeader = Font.custom("ReemKufi-Regular", size: 32)

        // Headers
        static let h1 = Font.custom("Rubik-Medium", size: 32)
        static let h2 = Font.custom("Rubik-Medium", size: 22)
        static let h3 = Font.custom("Rubik-Medium", size: 20)
        static let h4 = Font.custom("Rubik-Bold", size: 30)

        // Body
        static let body1 = Font.custom("Rubik-Regular", size: 18)
        static let body2 = Font.custom("Rubik-Regular", size: 16)

        // Titles
        static let title1 = Font.custom("Rubik-Medium", size: 18)
        static let title2 = Font.custom("Rubik-Medium", size: 16)
        static let title3 = Font.custom("Rubik-Medium", size: 14)
        static let title4 = Font.custom("Rubik-Regular", size: 14)
        static let subtitle1 = Font.custom("Rubik-Regular", size: 12)
        static let subtitle2 = Font.custom("Rubik-Medium", size: 12)
        static let subtitle3 = Font.custom("Rubik-Regular", size: 15)

        // Tab bar
        static let badge = Font.custom("Roboto-Medium", size: 10)
    }

    /// Spacing amounts used in Resell's design system
    enum Spacing {
        static let spacing64: CGFloat = 64.0
        static let spacing36: CGFloat = 36.0
        static let spacing16: CGFloat = 16.0
        static let spacing12: CGFloat = 12.0
        static let spacing8: CGFloat = 8.0

        static let horizontalPadding: CGFloat = 24.0
    }

    /// Notifications for pub/sub
    enum Notifications {
        static let LogoutUser = Notification.Name("LogoutUser")
        static let NewListingCreated = Notification.Name("NewListingCreated")
        /// Fired by `FirebaseNotificationService` whenever Firebase hands us a
        /// (new) FCM registration token. `userInfo["token"]` holds the string.
        /// Subscribers are responsible for syncing the value with the backend.
        static let FCMTokenUpdated = Notification.Name("FCMTokenUpdated")

        /// Posted when the user opens a push notification that includes a `transactionId`
        /// (same key in FCM `userInfo`). `userInfo["transactionId"]` is the backend id string.
        /// `MainTabView` routes to reviews if the sale is already completed, else Notifications.
        static let OpenTransactionDeepLink = Notification.Name("ResellOpenTransactionDeepLink")
        /// Posted when the buyer submits a review; `userInfo["transactionId"]` is the backend id.
        static let TransactionReviewSubmitted = Notification.Name("ResellTransactionReviewSubmitted")
    }

    /// Chat  categories used in Resell's design system
    static let chats = [
        FilterCategory(id: 0, title: ChatTab.purchases.rawValue),
        FilterCategory(id: 1, title: ChatTab.offers.rawValue),
        FilterCategory(id: 2, title: ChatTab.archived.rawValue)
    ]
    
    // TODO: Use this whenever working with conditions
    static let conditions = [
        FilterCategory(id: 0, title: "Never Used"),
        FilterCategory(id: 1, title: "Gently Used"),
        FilterCategory(id: 2, title: "Worn")
    ]

    /// Product filter categories used in Resell's design system
    static let filters = [
        FilterCategory(id: 0, title: "Recent"),
        FilterCategory(id: 1, title: "Clothing", color: Constants.Colors.filterPink),
        FilterCategory(id: 2, title: "Books", color: Constants.Colors.filterGreen) ,
        FilterCategory(id: 3, title: "School", color: Constants.Colors.filterLightGreen),
        FilterCategory(id: 4, title: "Electronics", color: Constants.Colors.filterPink),
        FilterCategory(id: 5, title: "Household", color: Constants.Colors.purpleWash),
        FilterCategory(id: 6, title: "Active", color: Constants.Colors.filterBlue),
        FilterCategory(id: 7, title: "Other", color: Constants.Colors.filterGray)
    ]

    /// The categories a listing can belong to: `filters` without the "Recent"
    /// pseudo-category, which is the only entry with no `color`.
    static let productCategories = filters.filter { $0.color != nil }

    /// Events a listing can be tagged with, in the order Explore and the Sell
    /// picker show them. The backend matches tag names exactly and creates any
    /// it hasn't seen, so a tag must not change once listings use it.
    static let eventSpaces = [
        EventSpace(tag: "homecoming", title: "Homecoming"),
        EventSpace(tag: "halloween", title: "Halloween"),
        EventSpace(tag: "formal", title: "Formal"),
        EventSpace(tag: "stpatricks", title: "St. Patrick's Day")
    ]

    static let notificationFilters = [
        FilterCategory(id: 0, title: "All"),
        FilterCategory(id: 1, title: "Messages"),
        FilterCategory(id: 2, title: "Requests"),
        FilterCategory(id: 3, title: "Bookmarks"),
        FilterCategory(id: 4, title: "Your Listings")
    ]

    static let chatMessageOptions: [ChatMessageOption] = [
        .negotiate,
//        .sendAvailability,
        .venmo
//        .viewAvailability
    ]

    static let dummyItemsData: [Item] = [
        Item(id: UUID(), title: "Justin", image: "justin", price: "100", category: "School"),
        Item(id: UUID(), title: "Justin", image: "justin_long", price: "100", category: "School"),
        Item(id: UUID(), title: "Justin", image: "justin_long", price: "100", category: "School"),
        Item(id: UUID(), title: "Justin", image: "justin", price: "100", category: "School"),
        Item(id: UUID(), title: "Justin", image: "justin_long", price: "100", category: "School"),
        Item(id: UUID(), title: "Justin", image: "justin", price: "100", category: "School"),
        Item(id: UUID(), title: "Justin", image: "justin", price: "100", category: "School"),
        Item(id: UUID(), title: "Justin", image: "justin_long", price: "100", category: "School"),
        Item(id: UUID(), title: "Justin", image: "justin_long", price: "100", category: "School"),
        Item(id: UUID(), title: "Justin", image: "justin", price: "100", category: "School"),
        Item(id: UUID(), title: "Justin", image: "justin_long", price: "100", category: "School"),
        Item(id: UUID(), title: "Justin", image: "justin", price: "100", category: "School"),
    ]

}

struct FilterCategory: Identifiable, Hashable {
    let id: Int
    let title: String
    let color: Color?
    
    init(id: Int, title: String, color: Color? = nil) {
         self.id = id
         self.title = title
         self.color = color
     }
}

enum ChatMessageOption: String {
    case negotiate = "Negotiate"
//    case sendAvailability = "Send Availability"
    case venmo = "Pay with Venmo"
//    case viewAvailability = "View Availability"
}
