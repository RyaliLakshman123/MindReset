//
//  HomeView.swift
//  Mind Reset
//
//  Created by Sameer Nikhil on 05/07/25.
//

import SwiftUI
import RiveRuntime
import AVFoundation

// MARK: - Dynamic Background Image Based on Day
private var dailyBackgroundImage: String {
    let images = [
        "Buddha",        // Sunday
        "ZenRocks",      // Monday
        "CalmForest",    // Tuesday
        "OceanWave",     // Wednesday
        "MountainLight", // Thursday
        "MorningSun",    // Friday
        "EveningSky"     // Saturday
    ]
    let weekday = Calendar.current.component(.weekday, from: Date()) - 1 // Sunday = 1
    return images[weekday % images.count]
}

let songs: [Song] = [
    Song(title: "Morning Calm", subtitle: "5 min", imageName: "meditation1", audioFileName: "BirdFlight"),
    Song(title: "Ocean Breeze", subtitle: "8 min", imageName: "meditation2", audioFileName: "CalmOcean"),
    Song(title: "Zen Wind", subtitle: "10 min", imageName: "meditation3", audioFileName: "WindChimes")
]
 
let relaxingSongs: [Song] = [ 
    Song(title: "Radio Active", subtitle: "by Imagine Dragons", imageName: "imagine dragons", audioFileName: "Radio_Active",  backgroundImage: "Imagine"), 
    Song(title: "Whatever It Takes", subtitle: "by Imagine Dragons", imageName: "imagine dragons", audioFileName: "Whatever_it_Takes", backgroundImage: "Imagine"),
    Song(title: "Something Just Like This", subtitle: "by ColdPlay & ChainSmokers", imageName: "coldplay", audioFileName: "Something_Just_Like_This", backgroundImage: "coldplaySong"),
    Song(title: "Starlit Calm", subtitle: "8 min", imageName: "meditation7", audioFileName: "starlit_calm", backgroundImage: "Imagine"),
    Song(title: "Echoes of Zen", subtitle: "9 min", imageName: "meditation8", audioFileName: "echoes_of_zen", backgroundImage: "Imagine"),
    Song(title: "Wind Flow", subtitle: "4 min", imageName: "meditation9", audioFileName: "wind_flow", backgroundImage: "Imagine"),
    Song(title: "Lunar Vibes", subtitle: "5 min", imageName: "meditation10", audioFileName: "lunar_vibes", backgroundImage: "Imagine"),
    Song(title: "Rainy Mood", subtitle: "7 min", imageName: "meditation11", audioFileName: "rainy_mood", backgroundImage: "Imagine"),
    Song(title: "Deep Grounding", subtitle: "6 min", imageName:  "meditation12", audioFileName: "deep_grounding", backgroundImage: "Imagine"),
    Song(title: "Cloud Drift", subtitle: "5 min", imageName: "meditation13", audioFileName: "cloud_drift", backgroundImage: "Imagine")
]

struct HomeView: View {
    // MARK: - State
    @State private var searchText = ""
    @State private var selectedCategory = "All"
    @State private var didTapMenu = false
    @State private var scrollOffset: CGFloat = 0
    @State private var showFullPlayer = false
    @State private var selectedSongIndex: Int = 0
    
    // MARK: - Constants
    let categories = ["All", "Relaxing", "Meditation", "Sleep", "Focus"]
    
    // MARK: - Rive Button
    let menuRiveIcon = RiveViewModel(
        fileName: "menu_button",
        stateMachineName: "State Machine",
        autoPlay: false
    )
    
    var body: some View {
        NavigationStack {
            ZStack {
                // MARK: - Dynamic Background
                Image(dailyBackgroundImage)
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
                
                LinearGradient(
                    gradient: Gradient(colors: [
                        .black.opacity(0.4),
                        .clear,
                        .black.opacity(0.6)
                    ]),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                
                VStack(spacing: 20) {
                    headerView
                        .padding(.horizontal, 20)
                        .padding(.top,20)
                    
                    ScrollView(showsIndicators: false) {
                        // MARK: - GeometryReader to Track Scroll Offset
                        GeometryReader { geo in
                            Color.clear
                                .preference(key: ScrollOffsetPreferenceKey.self, value: geo.frame(in: .global).minY)
                        }
                        .frame(height: 0)
                        
                        VStack(spacing: 20) {
                            searchBar.padding(.horizontal, 20)
                            categoryPills
                            contentCards
                            recentlyViewedSection.padding(.horizontal)
                            Spacer(minLength: 100)
                        }
                        .padding(.horizontal, 20)
                    }
                    .onPreferenceChange(ScrollOffsetPreferenceKey.self) { value in
                        scrollOffset = value
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarHidden(true)
            .background(Color.black)
        }
    }
    
    // MARK: - Dynamic Collapsing Header
    private var headerView: some View {
        let minY = max(scrollOffset, -80)
        let scale = max(0.8, 1 - minY / 300)
        let offset = minY / 2
        
        return HStack {
            VStack(alignment: .leading, spacing: 4) {
                ForEach(dailyMessage, id: \.self) { line in
                    Text(line)
                }
            }
            .font(.system(size: 32 * scale, weight: .bold))
            .foregroundColor(.white)
            .multilineTextAlignment(.leading)
            .padding(.horizontal, 20)
            .padding(.top, 20 + offset)
            
            Spacer()
        }
        .animation(.easeOut(duration: 0.25), value: scrollOffset)
    }
    
    // MARK: - Daily Quotes
    private var dailyMessage: [String] {
        let quotes: [[String]] = [
            ["Hear the note,", "Let it slow your thoughts,", "Feel the peace."],
            ["Close your eyes,", "Breathe in calm,", "Let go of the noise."],
            ["Inhale stillness,", "Exhale the rush,", "Find your centre."],
            ["Be here now,", "Let the world fade,", "Peace is within."],
            ["Quiet the mind,", "Listen to silence,", "Feel alive."],
            ["Let your breath guide you,", "Flow with each moment,", "Embrace serenity."],
            ["You are safe,", "You are calm,", "You are here."]
        ]
        let weekday = Calendar.current.component(.weekday, from: Date()) - 1
        return quotes[weekday % quotes.count]
    }
    
    // MARK: - Search Bar
    private var searchBar: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.black.opacity(0.5))
            TextField("Search sounds of stillness...", text: $searchText)
                .foregroundColor(.white)
                .placeholder(when: searchText.isEmpty) {
                    Text("Search sounds of stillness...")
                        .foregroundColor(.black.opacity(0.5))
                }
            Spacer()
            
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(.ultraThinMaterial)
        .cornerRadius(25)
        .padding(.horizontal, -10)
    }
    
    // MARK: - Category Pills
    private var categoryPills: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(categories, id: \.self) { category in
                    Button(action: { selectedCategory = category }) {
                        Text(category)
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(selectedCategory == category ? .black : .white)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 10)
                            .background(
                                selectedCategory == category
                                ? AnyShapeStyle(Color.white)
                                : AnyShapeStyle(.ultraThinMaterial)
                            )
                            .cornerRadius(20)
                    }
                }
            }
            .padding(.horizontal, 20)
        }
    }
    
    // MARK: - Content Cards (featured)
    private var contentCards: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 16) {
                mainFeaturedCard
            }
        }
    }
    
    private var mainFeaturedCard: some View {
        GeometryReader { _ in
            HStack(spacing: 16) {
                ForEach(swipeList) { card in
                    NavigationLink(
                        destination: DetailView(
                            title: card.title,
                            subtitle: card.subtitle,
                            imageName: card.image
                        )
                    ) {
                        GeometryReader { geo in
                            ZStack(alignment: .bottomLeading) {
                                Image(card.image)
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                                    .frame(width: geo.size.width, height: geo.size.height)
                                    .cornerRadius(15)
                                    .shadow(color: .black.opacity(0.15), radius: 8, x: 5, y: 10)
                                
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(card.title)
                                        .font(.system(size: 24, weight: .bold))
                                        .foregroundColor(.white)
                                    Text(card.subtitle)
                                        .font(.system(size: 16, weight: .medium))
                                        .foregroundColor(.white.opacity(0.8))
                                }
                                .padding(16)
                                .background(
                                    LinearGradient(
                                        gradient: Gradient(colors: [.clear, .black.opacity(0.6)]),
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                                .cornerRadius(15)
                            }
                        }
                        .scrollTransition(.interactive, axis: .horizontal) { view, phase in
                            view.scaleEffect(phase.isIdentity ? 1 : 0.80)
                        }
                    }
                }
            }
        }
        .frame(width: 1000, height: 300)
        .padding(.horizontal, 20)
    }
    
    // MARK: - Recently Viewed Section
 private var recentlyViewedSection: some View {
     VStack(alignment: .leading, spacing: 16) {
         Text("Relaxing Tracks")
             .font(.system(size: 20, weight: .bold))
             .foregroundColor(.white)
             .padding(.horizontal, 20)

         VStack(spacing: 16) {
             ForEach(Array(relaxingSongs.enumerated()), id: \.offset) { index, song in
                 Button {
                     selectedSongIndex = index
                     AudioManager.shared.playSongs(relaxingSongs, startIndex: index)
                     showFullPlayer = true
                 } label: {
                     HStack(spacing: 16) {
                         Image(song.imageName)
                             .resizable()
                             .scaledToFill()
                             .frame(width: 60, height: 60)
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

                         Image(systemName: "play.fill")
                             .foregroundColor(.white.opacity(0.6))
                     }
                     .padding(.horizontal, 20)
                 }
             }
         }
     }
     // ✅ Fullscreen MusicPlayerView
     .fullScreenCover(isPresented: $showFullPlayer) {
         MusicPlayerView(
             songs: relaxingSongs,
             startIndex: selectedSongIndex
         )
     }
 }
    
    private func recentlyViewedCard(index: Int) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            RoundedRectangle(cornerRadius: 12)
                .fill(LinearGradient(
                    gradient: Gradient(colors: [Color.blue.opacity(0.6), Color.purple.opacity(0.4)]),
                    startPoint: .topLeading, endPoint: .bottomTrailing
                ))
                .frame(width: 120, height: 80)
                .overlay(Button(action: {}) {
                    Image(systemName: "play.fill")
                        .foregroundColor(.white)
                        .frame(width: 32, height: 32)
                        .background(Color.white.opacity(0.2))
                        .clipShape(Circle())
                })
            
            Text("Meditation \(index + 1)")
            Text("5 min")
        }
        .font(.system(size: 14))
        .foregroundColor(.white)
    }
}

// MARK: - Placeholder Extension for TextField
extension View {
    func placeholder<Content: View>(
        when shouldShow: Bool,
        alignment: Alignment = .leading,
        @ViewBuilder placeholder: () -> Content
    ) -> some View {
        ZStack(alignment: alignment) {
            placeholder().opacity(shouldShow ? 1 : 0)
            self
        }
    }
}

// MARK: - Scroll Offset Preference Key
private struct ScrollOffsetPreferenceKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

#Preview {
    HomeView()
}
