//
//  DetailView.swift
//  Mind Reset
//
//  Created by Sameer Nikhil on 05/07/25.
//


import SwiftUI

struct DetailView: View {
    let title: String
    let subtitle: String
    let imageName: String

    // ✅ Correctly define multiple songs in an array
    let songs: [Song] = [
        Song(
            title: "Bird Flight",
            subtitle: "by Mind Reset",
            imageName: "relaxing",
            audioFileName: "bird_flight"
        ),
        Song(
            title: "Meditation",
            subtitle: "by Mind Reset",
            imageName: "relaxing",
            audioFileName: "meditation"
        ),
        Song(
            title: "Nature Investigation",
            subtitle: "by Mind Reset",
            imageName: "relaxing",
            audioFileName: "nature_investigation"
        ),
        Song(
            title: "Healing Water",
            subtitle: "by Mind Reset",
            imageName: "relaxing",
            audioFileName: "Healing_Water"
        ),
        Song(
            title: "Nature Documentry",
            subtitle: "by Mind Reset",
            imageName: "relaxing",
            audioFileName: "nature_documentry"
        ),
        Song(
            title: "Nature's Wonders",
            subtitle: "by Mind Reset",
            imageName: "relaxing",
            audioFileName: "nature_wonder"
        ),
        Song(
            title: "Peaceful Meditation",
            subtitle: "by Mind Reset",
            imageName: "relaxing",
            audioFileName: "peaceful_meditation"
        ),
        Song(
            title: "Sunshine Chillout",
            subtitle: "by Mind Reset",
            imageName: "relaxing",
            audioFileName: "sunshine_chillout"
        ),
        Song(
            title: "Peaceful Nature",
            subtitle: "by Mind Reset",
            imageName: "relaxing",
            audioFileName: "peaceful_nature"
        ),
        Song(
            title: "Water Fluid",
            subtitle: "by Mind Reset",
            imageName: "relaxing",
            audioFileName: "water_fluid"
        )
    ]

    var body: some View {
        NavigationStack {
                ZStack {
                    Image(imageName)
                        .resizable()
                        .scaledToFill()
                        .ignoresSafeArea()
                        .blur(radius: 3)
                   
                    VStack(alignment: .leading, spacing: 20) {
                        Text(title)
                            .font(.system(size: 36, weight: .bold, design: .default)) // responsive sizing
                            .foregroundColor(.white)
                            .lineLimit(2)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, 30)
                      
                        ScrollView(showsIndicators: false) {
                        ForEach(Array(songs.enumerated()), id: \.offset) { index, song in
                            NavigationLink(destination: MusicPlayerView(songs: songs, startIndex: index)
                                .onAppear {
                                            AudioManager.shared.playSongs(songs, startIndex: index)
                                        }
                            ) {
                                HStack(spacing: 16) {
                                    Image(song.imageName)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 60, height: 60)
                                        .clipped()
                                        .cornerRadius(12)
                                    
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(song.title)
                                            .font(.headline)
                                            .foregroundColor(.white)
                                        Text(song.subtitle)
                                            .font(.subheadline)
                                            .foregroundColor(.white.opacity(0.7))
                                    }
                                    
                                    Spacer()
                                    
                                    Image(systemName: "chevron.right")
                                        .foregroundColor(.white.opacity(0.6))
                                }
                                .padding()
                                
                                //.background(.ultraThinMaterial)
                                //.cornerRadius(15)
                            }
                            
                        }
                        // below spacer and padding will move the songs up
                        Spacer()
                            .padding(.top, -90)
                    }
                    .padding()
                }
               
                
            }
                
        }
    }
}

#Preview {
    DetailView(title: "Featured Track", subtitle: "These Moments", imageName: "MountainSmoke")
}
