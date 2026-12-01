//
//  TransactionConfirmationPopup.swift
//  Resell
//
//  Created on 1/27/26.
//

import SwiftUI

struct TransactionConfirmationPopup: View {
    
    // MARK: - Properties
    
    @EnvironmentObject var router: Router
    @Binding var isPresented: Bool
    
    let notification: Notifications
    let onConfirm: (Bool, Transaction?) -> Void
    
    @State private var isLoading = false
    
    private var postTitle: String {
        notification.data.postTitle ?? "this item"
    }
    
    private var sellerName: String {
        notification.data.sellerUsername ?? "the seller"
    }
    
    // MARK: - UI
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.4)
                .ignoresSafeArea()
                .onTapGesture {
                    if !isLoading {
                        isPresented = false
                    }
                }
            
            VStack(spacing: 20) {
                VStack(spacing: 8) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 48))
                        .foregroundColor(Constants.Colors.resellPurple)
                    
                    Text("Confirm Transaction")
                        .font(.custom("Rubik-Medium", size: 22))
                        .foregroundColor(Constants.Colors.textPrimary)
                }
                
                Text("Did your meetup for **\(postTitle)** with **\(sellerName)** happen?")
                    .font(.custom("Rubik-Regular", size: 16))
                    .foregroundColor(Constants.Colors.secondaryGray)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 8)
                
                VStack(spacing: 12) {
                    Button {
                        handleConfirmation(completed: true)
                    } label: {
                        HStack {
                            if isLoading {
                                ProgressView()
                                    .tint(.white)
                            } else {
                                Image(systemName: "checkmark")
                                Text("Yes, it happened!")
                            }
                        }
                        .font(.custom("Rubik-Medium", size: 16))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 48)
                        .background(Constants.Colors.resellPurple)
                        .cornerRadius(24)
                    }
                    .disabled(isLoading)
                    
                    Button {
                        handleConfirmation(completed: false)
                    } label: {
                        HStack {
                            Image(systemName: "xmark")
                            Text("No, it didn't happen")
                        }
                        .font(.custom("Rubik-Medium", size: 16))
                        .foregroundColor(Constants.Colors.secondaryGray)
                        .frame(maxWidth: .infinity)
                        .frame(height: 48)
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(24)
                    }
                    .disabled(isLoading)
                    
                    Button {
                        isPresented = false
                    } label: {
                        Text("Remind me later")
                            .font(.custom("Rubik-Regular", size: 14))
                            .foregroundColor(Constants.Colors.secondaryGray)
                    }
                    .disabled(isLoading)
                }
            }
            .padding(24)
            .background(Constants.Colors.surface)
            .cornerRadius(16)
            .shadow(color: .black.opacity(0.15), radius: 20, x: 0, y: 10)
            .padding(.horizontal, 32)
        }
    }
    
    // MARK: - Functions

    /// In-app / push **transaction_confirmation** notifications remain the dedicated “remind
    /// user to confirm the meetup” path; chat **Mark sale complete** is an additional entry
    /// point that calls the same `completeTransaction` API when `completed == true`.
    private func handleConfirmation(completed: Bool) {
        guard let transactionId = notification.data.transactionId else {
            isPresented = false
            return
        }
        
        isLoading = true
        
        Task {
            do {
                var transaction: Transaction? = nil
                
                if completed {
                    let response = try await NetworkManager.shared.completeTransaction(transactionId: transactionId)
                    transaction = response.transaction
                }
                
                await MainActor.run {
                    isLoading = false
                    isPresented = false
                    onConfirm(completed, transaction)
                    
                    if completed, let tx = transaction {
                        let uid = GoogleAuthManager.shared.user?.firebaseUid
                        let isBuyer = (tx.buyer?.firebaseUid == uid)
                            || (notification.data.buyerId == uid)
                        if isBuyer {
                            router.push(.completedTransaction(tx))
                        }
                    }
                }
            } catch {
                await MainActor.run {
                    isLoading = false
                    isPresented = false
                }
                NetworkManager.shared.logger.error("Error confirming transaction: \(error.localizedDescription)")
            }
        }
    }
}
