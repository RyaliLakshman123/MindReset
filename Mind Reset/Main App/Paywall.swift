//
//  Paywall.swift
//  Mind Reset
//
//  Created by Sameer Nikhil on 14/07/25.
//

import SwiftUI
import RevenueCat
import RevenueCatUI

struct Paywall: View {
    @Binding var isPremium: Bool
    @Environment(\.dismiss) private var dismiss
    
    @State private var showError = false
    @State private var errorMessage = ""
    @State private var isLoading = true
    @State private var currentOffering: Offering?
    
    var body: some View {
        ZStack {
            if isLoading {
                LoadingView()
            } else {
                if let offering = currentOffering {
                    // 🎨 This will show your paywall design: pwa0ccece8eb8d43a8
                    PaywallView(offering: offering)
                        .onPurchaseCompleted { customerInfo in
                            print("✅ Purchase completed!")
                            handlePurchaseSuccess(customerInfo)
                        }
                        .onPurchaseFailure { error in
                            print("❌ Purchase failed: \(error)")
                            handleError(error)
                        }
                        .onRestoreCompleted { customerInfo in
                            print("🔄 Restore completed!")
                            handlePurchaseSuccess(customerInfo)
                        }
                        .onRestoreFailure { error in
                            print("❌ Restore failed: \(error)")
                            handleError(error)
                        }
                } else {
                    // Fallback UI
                    NoOfferingView {
                        dismiss()
                    }
                }
            }
        }
        .onAppear {
            loadOffering()
        }
        .alert("Purchase Error", isPresented: $showError) {
            Button("OK") { showError = false }
        } message: {
            Text(errorMessage)
        }
    }
    
     private func loadOffering() {
         print("🔍 Loading offerings...")
         print("📱 Bundle ID: \(Bundle.main.bundleIdentifier ?? "Unknown")")
         
         Purchases.shared.getOfferings { offerings, error in
             DispatchQueue.main.async {
                 if let error = error {
                     print("❌ Error loading offerings: \(error)")
                     self.errorMessage = "Failed to load premium options: \(error.localizedDescription)"
                     self.showError = true
                     self.isLoading = false
                 } else if let offerings = offerings {
                     print("✅ Offerings loaded successfully!")
                     
                     // Use current (default) offering - which will be "Annual"
                     if let currentOffering = offerings.current {
                         print("🎯 Using default offering: \(currentOffering.identifier)")
                         print("📦 Products count: \(currentOffering.availablePackages.count)")
                         
                         for package in currentOffering.availablePackages {
                             print("   - Product: \(package.storeProduct.productIdentifier)")
                         }
                         
                         self.currentOffering = currentOffering
                     } else {
                         print("❌ No default offering found")
                         self.errorMessage = "No premium options available"
                         self.showError = true
                     }
                     
                     self.isLoading = false
                 }
             }
         }
     }
    
    private func handlePurchaseSuccess(_ customerInfo: CustomerInfo) {
        print("🔍 Purchase successful! Checking entitlements...")
        
        // Check for "pro" entitlement (your entitlement name)
        let hasPro = customerInfo.entitlements.all["pro"]?.isActive == true
        print("💎 Pro entitlement active: \(hasPro)")
        
        // Log all entitlements for debugging
        print("📜 All entitlements:")
        for (key, entitlement) in customerInfo.entitlements.all {
            print("   - \(key): \(entitlement.isActive ? "Active" : "Inactive")")
        }
        
        if hasPro {
            isPremium = true
            
            // Haptic feedback
            let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
            impactFeedback.impactOccurred()
            
            print("🎉 Welcome to Mind Reset Pro!")
            
            // Close paywall
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                dismiss()
            }
        } else {
            print("⚠️ Purchase completed but pro entitlement not found")
            // Still set premium to true since purchase was successful
            isPremium = true
            dismiss()
        }
    }
    
    private func handleError(_ error: Error) {
        print("💥 Purchase error: \(error)")
        errorMessage = error.localizedDescription
        showError = true
    }
}

struct LoadingView: View {
    var body: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: [Color.green, Color.black]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 20) {
                Image(systemName: "leaf.circle.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.white)
                
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    .scaleEffect(1.2)
                
                Text("Loading Premium Options...")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.white.opacity(0.8))
            }
        }
    }
}

struct NoOfferingView: View {
    let onClose: () -> Void
    
    var body: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: [Color.green, Color.black]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 20) {
                Image(systemName: "gear")
                    .font(.system(size: 60))
                    .foregroundColor(.white)
                
                Text("Premium Features")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.white)
                
                Text("Premium subscriptions are being set up. Please try again in a few moments.")
                    .font(.system(size: 16))
                    .foregroundColor(.white.opacity(0.8))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
                
                Button("Close") {
                    onClose()
                }
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.black)
                .frame(width: 120, height: 44)
                .background(Color.white)
                .cornerRadius(22)
            }
        }
    }
}

#Preview {
    Paywall(isPremium: .constant(false))
}
