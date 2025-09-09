//
//  MusicPlayerView.swift
//  Mind Reset
//
//  Created by Sameer Nikhil on 05/07/25.
//

import SwiftUI
import AVFoundation

struct MusicPlayerView: View {
    let playlist: [Song]
    let startIndex: Int
    @Environment(\.dismiss) var dismiss
    @ObservedObject private var audioManager = AudioManager.shared
    @State private var currentTime: TimeInterval = 0
    @State private var duration: TimeInterval = 1
    @State private var timer: Timer?
    
    init(songs: [Song], startIndex: Int) {
        self.playlist = songs
        self.startIndex = startIndex
    }
    
    var body: some View {
        ZStack {
            // 🌿 Background image
            Image(audioManager.currentSong?.backgroundImage ?? "relaxing")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
                .zIndex(0) // Ensure it's always at the back
            
            VStack {
                // 🔙 Back button
                HStack {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.title2)
                            .foregroundColor(.white)
                            .padding(12)
                            .background(.white.opacity(0.2))
                            .clipShape(Circle())
                    }
                    Spacer()
                }
                .padding(.top, -12)
                .padding(.horizontal, 30)
                
                Spacer()
                
                // 🎵 Dynamic song title & subtitle
                VStack(spacing: 8) {
                    Text(audioManager.currentSong?.title ?? "")
                        .font(.system(size: 38, weight: .bold, design: .serif))
                        .foregroundColor(.white)
                }
                .padding(.horizontal, -150)
                
                // ❤️🎵⏱ Icons row
                VStack {
                    HStack(spacing: 50) {
                        HStack {
                            Image(systemName: "heart.fill")
                                .padding()
                            Image(systemName: "music.note")
                                .padding()
                            Image(systemName: "timer")
                                .padding()
                        }
                        .padding(.leading, -140)
                    }
                    .foregroundColor(.white.opacity(0.85))
                    .font(.title2)
                    .padding(.top, -20)
                }
                
                // ▶️ Playback and Time
                VStack(spacing: 20) {
                    // ⏱ Time & slider
                    VStack(spacing: 8) {
                        Slider(value: $currentTime, in: 0...duration, onEditingChanged: { editing in
                            // We'll handle this with AudioManager later if needed
                        })
                        .accentColor(.white)
                        
                        HStack {
                            Text(formatTime(currentTime))
                            Spacer()
                            Text(formatTime(duration))
                        }
                        .font(.subheadline)
                        .foregroundColor(.white)
                    }
                    .padding(.horizontal)
                    
                    // ⏯ Play/Pause Button
                    HStack(spacing: 90) {
                        Button {
                            audioManager.previousSong()
                        } label: {
                            Image(systemName: "backward.fill")
                                .resizable()
                                .frame(width: 40, height: 30)
                                .foregroundColor(.white)
                        }
                        .padding(.bottom, 60)
                        
                        Button {
                            audioManager.togglePlayPause()
                        } label: {
                            Image(systemName: audioManager.isPlaying ? "pause" : "play.fill")
                                .resizable()
                                .frame(width: 20, height: 20)
                                .padding(24)
                                .background(.white.opacity(0.2))
                                .clipShape(Circle())
                                .foregroundColor(.white)
                        }
                        .padding(.bottom, 60)
                        
                        Button {
                            audioManager.nextSong()
                        } label: {
                            Image(systemName: "forward.fill")
                                .resizable()
                                .frame(width: 40, height: 30)
                                .foregroundColor(.white)
                        }
                        .padding(.bottom, 60)
                    }
                }
                .padding(.horizontal)
            }
        }
        .navigationBarBackButtonHidden(true)
        .navigationBarHidden(true)
    }
    
    func formatTime(_ time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}

#Preview {
    MusicPlayerView(
        songs: [
            Song(title: "Bird Flight", subtitle: "", imageName: "OceanWave", audioFileName: "bird_flight"),
            Song(title: "Meditation", subtitle: "Sunrise_Meditation", imageName: "MorningSun", audioFileName: "meditation"),
            Song(title: "Nature Investigation", subtitle: "Bamboo Garden Vibes", imageName: "ZenRocks", audioFileName: "natute_investigation")
        ],
        startIndex: 0
    )
}
