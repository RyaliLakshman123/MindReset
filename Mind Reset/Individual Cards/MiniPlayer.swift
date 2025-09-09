//
//  MiniPlayer.swift
//  Mind Reset
//
//  Created by Sameer Nikhil on 08/07/25.
//

import SwiftUI

struct MiniPlayer: View {
    @ObservedObject private var audioManager = AudioManager.shared
    @State private var showFullPlayer = false
    
    var body: some View {
        if audioManager.currentSong != nil {
            HStack(spacing: 0) {
                // Album Art
                if let song = audioManager.currentSong {
                    Image(song.imageName)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 55, height: 55)
                        .cornerRadius(8)
                        .padding(.leading, 12)
                }
                
                // Song Info
                VStack(alignment: .leading, spacing: 4) {
                    Text(audioManager.currentSong?.title ?? "")
                        .font(.system(size: 14, weight: .medium))
                        .lineLimit(1)
                        .foregroundColor(.white)
                    
                    Text(audioManager.currentSong?.subtitle ?? "")
                        .font(.system(size: 12))
                        .foregroundColor(.white.opacity(0.7))
                        .lineLimit(1)
                }
                .padding(.leading, 12)
                
                Spacer()
                
                // Controls
                HStack(spacing: 20) {
                    Button(action: {
                        audioManager.togglePlayPause()
                    }) {
                        Image(systemName: audioManager.isPlaying ? "pause.fill" : "play.fill")
                            .font(.system(size: 24))
                            .foregroundColor(.white)
                    }
                    
                    Button(action: {
                        audioManager.nextSong()
                    }) {
                        Image(systemName: "forward.fill")
                            .font(.system(size: 20))
                            .foregroundColor(.white)
                    }
                }
                .padding(.trailing, 20)
            }
            .frame(height: 65)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color("Green").opacity(0.95))
                    .background(.ultraThinMaterial)
                    .cornerRadius(12)
                    .shadow(color: Color.black.opacity(0.3), radius: 10, y: 5)
            )
            .onTapGesture {
                showFullPlayer = true
            }
            .fullScreenCover(isPresented: $showFullPlayer) {
                NavigationView {
                    MusicPlayerView(
                        songs: audioManager.songs,
                        startIndex: audioManager.currentIndex
                    )
                }
            }
        }
    }
}
#Preview {
    MiniPlayer()
}
