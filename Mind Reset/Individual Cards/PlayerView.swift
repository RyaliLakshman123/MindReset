//
//  PlayerView.swift
//  Mind Reset
//
//  Created by Sameer Nikhil on 08/07/25.
//


import SwiftUI

struct PlayerView: View {
    @Environment(\.dismiss) var dismiss
    @ObservedObject private var audioManager = AudioManager.shared
    
    var body: some View {
        ZStack {
            // Background
            LinearGradient(
                colors: [Color("Green").opacity(0.3), Color("Green")],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            VStack(spacing: 30) {
                // Header
                HStack {
                    Button(action: { dismiss() }) {
                        Image(systemName: "chevron.down")
                            .font(.title2)
                            .foregroundColor(.white)
                    }
                    
                    Spacer()
                    
                    Text("Now Playing")
                        .font(.headline)
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    Button(action: {}) {
                        Image(systemName: "ellipsis")
                            .font(.title2)
                            .foregroundColor(.white)
                    }
                }
                .padding()
                
                Spacer()
                
                // Album Art
                if let song = audioManager.currentSong {
                    Image(song.imageName)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(maxWidth: 300, maxHeight: 300)
                        .cornerRadius(20)
                        .shadow(radius: 20)
                        .padding(.horizontal, 40)
                }
                
                // Song Info
                VStack(spacing: 8) {
                    Text(audioManager.currentSong?.title ?? "")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                    
                    Text(audioManager.currentSong?.subtitle ?? "")
                        .font(.title3)
                        .foregroundColor(.white.opacity(0.8))
                }
                .padding(.horizontal)
                
                Spacer()
                
                // Playback Controls
                HStack(spacing: 40) {
                    Button(action: { audioManager.previousSong() }) {
                        Image(systemName: "backward.fill")
                            .font(.system(size: 30))
                            .foregroundColor(.white)
                    }
                    
                    Button(action: { audioManager.togglePlayPause() }) {
                        Image(systemName: audioManager.isPlaying ? "pause.circle.fill" : "play.circle.fill")
                            .font(.system(size: 70))
                            .foregroundColor(.white)
                    }
                    
                    Button(action: { audioManager.nextSong() }) {
                        Image(systemName: "forward.fill")
                            .font(.system(size: 30))
                            .foregroundColor(.white)
                    }
                }
                
                Spacer()
            }
        }
    }
}

#Preview {
    PlayerView()
}
