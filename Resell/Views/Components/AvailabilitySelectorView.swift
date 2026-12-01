//
//  AvailabilitySelectorView.swift
//  Resell
//
//  Created by Richie Sun on 11/30/24.
//

import FirebaseFirestore
import SwiftUI

struct AvailabilitySelectorView: View {

    // MARK: - Properties

    @State private var selectedCells: Set<CellIdentifier> = []
    @State private var draggedCells: Set<CellIdentifier> = []
    @State private var toggleSelectionMode: Bool? = nil
    @State private var currentPage: Int = 0
    @State private var isMovingForward: Bool = true

    @Binding var isPresented: Bool
    @Binding var selectedDates: [Availability]
    @Binding var didSubmit: Bool
    @Binding var isEditing: Bool
    // isEditing should be a binding var thats set by the prior view
//    var isEditing: Bool = true
    var proposerName: String? = nil
    let dates: [String] = generateDates()
    let times: [String] = generateTimes()

    private var paginatedDates: [ArraySlice<String>] {
        stride(from: 0, to: dates.count, by: 3).map {
            dates[$0..<min($0 + 3, dates.count)]
        }
    }

    private let cellHeight = UIScreen.height / 12 - 25

    // MARK: - UI

    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Button(action: goToPreviousPage) {
                    Image(systemName: "chevron.left")
                        .font(Constants.Fonts.h1)
                        .foregroundColor(currentPage > 0 ? Constants.Colors.textPrimary : Color.clear)
                }
                .disabled(currentPage == 0)

                Spacer()

                VStack {
                    Text(isEditing ? "When are you free to meet?" : "\(proposerName ?? "")'s Availability")
                        .font(Constants.Fonts.title1)
                        .foregroundColor(Constants.Colors.textPrimary)
                        .padding(.top)

                    Text(isEditing ? "Click and drag cells to select meeting times" : "Select a 30-minute block to propose a meeting.")
                        .font(Constants.Fonts.body2)
                        .foregroundColor(Constants.Colors.secondaryGray)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                }

                Spacer()

                Button(action: goToNextPage) {
                    Image(systemName: "chevron.right")
                        .font(Constants.Fonts.h1)
                        .foregroundColor(currentPage < paginatedDates.count - 1 ? Constants.Colors.textPrimary : Constants.Colors.secondaryGray)
                }
                .disabled(currentPage >= paginatedDates.count - 1)
            }

            ZStack {
                ForEach(Array(paginatedDates.indices), id: \.self) { index in
                    HStack(spacing: 0) {
                        VStack(spacing: 0) {
                            ForEach(times, id: \.self) { time in
                                VStack {
                                    Text(time)
                                        .font(Constants.Fonts.title2)
                                        .foregroundStyle(Constants.Colors.textPrimary)
                                        .multilineTextAlignment(.trailing)
                                    Spacer()
                                }
                                .frame(width: 80, height: cellHeight)
                            }
                        }
                        .padding(.top, 36)

                        //title 1, body 1

                        HStack(spacing: 0) {
                            ForEach(Array(paginatedDates[index]), id: \.self) { date in
                                VStack(spacing: 0) {
                                    Text(date.partBeforeComma)
                                        .font(Constants.Fonts.title4)
                                        .foregroundStyle(Constants.Colors.textPrimary)
                                        .multilineTextAlignment(.center)
                                        .frame(height: 35)
                                        .padding(.bottom, 8)

                                    ForEach(times, id: \.self) { time in
                                            CellView(
                                                isSelectedTop: selectedCells.contains(CellIdentifier(date: date, time: "\(time) Top")),
                                                isSelectedBottom: selectedCells.contains(CellIdentifier(date: date, time: "\(time) Bottom")),
                                                isHighlightedTop: draggedCells.contains(CellIdentifier(date: date, time: "\(time) Top")),
                                                isHighlightedBottom: draggedCells.contains(CellIdentifier(date: date, time: "\(time) Bottom"))
                                            )
                                        .frame(width: UIScreen.width / 5 + 10, height: cellHeight)
                                    }
                                }
                            }
                        }
                        // TODO: Slow down scroll speed and fix functionality for removing cells from availability
                        .background(
                            GeometryReader { geo in
                                Color.clear
                                    .contentShape(Rectangle())
                                    .gesture(
                                        DragGesture(minimumDistance: 0)
                                            .onChanged { value in
                                                if isEditing {
                                                    if let identifier = mapDragLocationToCell(
                                                        location: value.location,
                                                        in: geo.frame(in: .local),
                                                        dates: Array(paginatedDates[index]),
                                                        times: times,
                                                        cellHeight: cellHeight
                                                    ) {
                                                        if toggleSelectionMode == nil {
                                                            toggleSelectionMode = selectedCells.contains(identifier) ? false : true
                                                        }
                                                        draggedCells.insert(identifier)
                                                    }
                                                }
                                            }
                                            .onEnded { _ in
                                                if let toggleSelectionMode = toggleSelectionMode {
                                                    if toggleSelectionMode {
                                                        selectedCells.formUnion(draggedCells)
                                                    } else {
                                                        selectedCells.subtract(draggedCells)
                                                    }
                                                }
                                                draggedCells.removeAll()
                                                toggleSelectionMode = nil
                                            }
//                                            .onTapGesture {
//                                                if isEditing {
//                                                    let isTopHalf = geometry.frame(in: .local).midY < cellHeight / 2
//                                                    toggleCellSelection(date: date, time: time, isTopHalf: isTopHalf)
//                                                }
//                                            }
                                    )
                            }
                        )
                    }
                    .offset(x: index < currentPage ? -UIScreen.main.bounds.width : index > currentPage ? UIScreen.main.bounds.width : 0)
                    .animation(.easeInOut(duration: 0.3), value: currentPage)
                }
            }

            Spacer()

            PurpleButton(text: isEditing ? "Send" : "Propose", action: saveAvailability)

            Spacer()
        }
        .padding(.horizontal)
        .padding(.top, 32)
        .background(Constants.Colors.background)
        .onAppear(perform: initializeSelectedCells)
    }

    // MARK: - Functions
    private func mapDragLocationToCell(
            location: CGPoint,
            in frame: CGRect,
            dates: [String],
            times: [String],
            cellHeight: CGFloat
        ) -> CellIdentifier? {
        let columnWidth = (UIScreen.width / 5 + 10)
        let rowHeight = cellHeight

        // Column index: which date
        let col = Int(location.x / columnWidth)
        guard col >= 0, col < dates.count else { return nil }

        // Row index: which time slot
        let row = Int((location.y - 35) / rowHeight) // adjust for header height
        guard row >= 0, row < times.count else { return nil }

        let isTopHalf = (location.y.truncatingRemainder(dividingBy: rowHeight)) < rowHeight / 2
        let date = dates[col]
        let time = times[row]

        return CellIdentifier(date: date, time: isTopHalf ? "\(time) Top" : "\(time) Bottom")
    }


    private func initializeSelectedCells() {
        for block in selectedDates {
            let startDate = block.startDate

            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "E \nMMM d, yyyy"
            let dateString = dateFormatter.string(from: startDate)

            let timeFormatter = DateFormatter()
            timeFormatter.dateFormat = "h:mm a"

            let calendar = Calendar.current
            let minute = calendar.component(.minute, from: startDate)
            let isTopHalf = (minute != 30)

            let adjustedTime = isTopHalf ? startDate : startDate.adding(minutes: -30)
            let timeString = timeFormatter.string(from: adjustedTime)

            let halfIdentifier = isTopHalf ? "\(timeString) Top" : "\(timeString) Bottom"
            let identifier = CellIdentifier(date: dateString, time: halfIdentifier)
            selectedCells.insert(identifier)
        }
    }

    private func goToPreviousPage() {
        if currentPage > 0 {
            isMovingForward = false
            currentPage -= 1
        }
    }

    private func goToNextPage() {
        if currentPage < paginatedDates.count - 1 {
            isMovingForward = true
            currentPage += 1
        }
    }

    private func toggleCellSelection(date: String, time: String, isTopHalf: Bool) {
        let halfIdentifier = isTopHalf ? "\(time) Top" : "\(time) Bottom"
        let identifier = CellIdentifier(date: date, time: halfIdentifier)

        if selectedCells.contains(identifier) {
            selectedCells.remove(identifier)
        } else {
            selectedCells.insert(identifier)
        }
    }

    private func saveAvailability() {
        selectedDates = selectedCells.compactMap { createDate(from: $0.date, timeString: $0.time) }

        didSubmit = true
        isPresented = false
    }

    private func createDate(from dateString: String, timeString: String) -> Availability? {
        let cleanDateString = dateString.replacingOccurrences(of: "\n", with: " ")
        let cleanTimeString = timeString.replacingOccurrences(of: " Top", with: "").replacingOccurrences(of: " Bottom", with: "")

        let combinedString = "\(cleanDateString) \(cleanTimeString)"

        let formatter = DateFormatter()
        formatter.dateFormat = "E MMM d, yyyy h:mm a"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone.current

        if var parsedDate = formatter.date(from: combinedString) {
            if timeString.contains("Bottom") {
                parsedDate = parsedDate.adding(minutes: 30)
            }

            return Availability(startDate: parsedDate, endDate: parsedDate.adding(minutes: 30))
        } else {
            return nil
        }
    }
}

// MARK: - CellView

struct CellView: View {

    let isSelectedTop: Bool
    let isSelectedBottom: Bool
    let isHighlightedTop: Bool
    let isHighlightedBottom: Bool

    private let cellHeight = UIScreen.height / 12 - 25

    var body: some View {
        ZStack {
            Rectangle()
                .fill(isHighlightedTop
                      ? (isSelectedTop ? Constants.Colors.resellPurple.opacity(0.3) : Constants.Colors.resellPurple.opacity(0.5))
                      : (isSelectedTop ? Constants.Colors.resellPurple : Color.clear))
                .frame(width: UIScreen.width / 5 + 10, height: cellHeight / 2)
                .offset(y: -cellHeight / 4)

            Rectangle()
                .fill(isHighlightedBottom
                      ? (isSelectedBottom ? Constants.Colors.resellPurple.opacity(0.3) : Constants.Colors.resellPurple.opacity(0.5))
                      : (isSelectedBottom ? Constants.Colors.resellPurple : Color.clear))
                .frame(width: UIScreen.width / 5 + 10, height: cellHeight / 2)
                .offset(y: cellHeight / 4)

            Rectangle()
                .stroke(Color.gray.opacity(0.5), lineWidth: 0.5)
                .frame(width: UIScreen.width / 5 + 10, height: cellHeight)
        }
    }
}


// MARK: - CellIdentifier
struct CellIdentifier: Hashable {
    let date: String
    let time: String
}

// MARK: - Helper Functions
func generateDates() -> [String] {
    let formatter = DateFormatter()
    formatter.dateFormat = "E \nMMM d, yyyy"

    return (0..<30).compactMap {
        Calendar.current.date(byAdding: .day, value: $0, to: Date())
    }.map { formatter.string(from: $0) }
}

func generateTimes() -> [String] {
    let formatter = DateFormatter()
    formatter.dateFormat = "h:mm a"

    let startHour = 9
    let endHour = 20
    return (startHour...endHour).map { hour in
        let date = Calendar.current.date(bySettingHour: hour, minute: 0, second: 0, of: Date())!
        return formatter.string(from: date)
    }
}
