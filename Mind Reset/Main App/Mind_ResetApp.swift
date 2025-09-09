//
//  Mind_ResetApp.swift
//  Mind Reset
//
//  Created by Sameer Nikhil on 04/07/25.
//

import SwiftUI
import RevenueCat
import AVFoundation  

@main
struct Mind_ResetApp: App {
    
    init() {
        // Configure audio session first
        configureAudioSession()
        
        // Enable remote control events
        UIApplication.shared.beginReceivingRemoteControlEvents()
        
        // Configure RevenueCat
        Purchases.logLevel = .debug
        Purchases.configure(withAPIKey: "appl_rOSwfPOWCmAnqHnvjjmznwwJsdY")
        
         //👤 Set user ID (optional but recommended)
                 Purchases.shared.logIn("user_id") { customerInfo, created, error in }
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
    
    private func configureAudioSession() {
        do {
            try AVAudioSession.sharedInstance().setCategory(
                AVAudioSession.Category.playback,
                mode: AVAudioSession.Mode.default,
                options: []
            )
            try AVAudioSession.sharedInstance().setActive(true)
            print("✅ Audio session configured for background playback")
        } catch {
            print("❌ Failed to configure audio session: \(error)")
        }
    }
}
