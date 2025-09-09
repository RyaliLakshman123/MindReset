//
//  ContentView.swift
//  Mind Reset
//
//  Created by Sameer Nikhil on 04/07/25.
//

import SwiftUI
import RiveRuntime

struct ContentView: View {
    @State var show = false
    @State var isOpen = false
    var button = RiveViewModel(fileName: "menu_button", stateMachineName: "State Machine", autoPlay: false)
    @State private var showMenuButton: Bool = true
    @AppStorage("selectedMenu") var selectedMenu: SelectedMenu = .home
    @State private var isInMusicPlayer = false
    
    var body: some View {
        ZStack {
            Color("Green").ignoresSafeArea()
            
            // Side Menu
            SideMenu()
                .padding(.top, 50)
                .opacity(isOpen ? 1 : 0)
                .offset(x: isOpen ? 0 : -300)
                .rotation3DEffect(.degrees(isOpen ? 0 : 30), axis: (x: 0, y: 1, z: 0))
                .ignoresSafeArea(.all, edges: .top)
            
            // Main Content with MiniPlayer
            ZStack(alignment: .bottom) {
                // Your existing HomeView with 3D effect
                Group {
                    switch selectedMenu {
                    case .home:
                        HomeView()
                            .onAppear {
                                isInMusicPlayer = false
                            }
                            .environment(\.isInMusicPlayer, $isInMusicPlayer)
                    case .search:
                        Text("Search View")
                            .onAppear {
                                isInMusicPlayer = false
                            }
                    case .favorites:
                        Text("Favorites View")
                            .onAppear {
                                isInMusicPlayer = false
                            }
                    default:
                        HomeView()
                            .onAppear {
                                isInMusicPlayer = false
                            }
                    }
                }
                .safeAreaInset(edge: .bottom) {
                    Color.clear.frame(height: 80)
                }
                .safeAreaInset(edge: .top) {
                    Color.clear.frame(height: 104)
                }
                .mask(RoundedRectangle(cornerRadius: 30, style: .continuous))
                .rotation3DEffect(.degrees(isOpen ? 30 : 0), axis: (x: 0, y: -1, z: 0), perspective: 1)
                .offset(x: isOpen ? 265 : 0)
                .scaleEffect(isOpen ? 0.9 : 1)
                .scaleEffect(show ? 0.92 : 1)
                .ignoresSafeArea()
                
                // Mini Player - Only show when not in side menu and not in music player
                if !isOpen && !isInMusicPlayer {
                    VStack {
                        Spacer()
                        MiniPlayer()
                            .padding(.horizontal)
                            .padding(.bottom, 60)
                            .offset(x: isOpen ? -265 : 0)
                            .environment(\.isInMusicPlayer, $isInMusicPlayer)
                    }
                }
            }
            
            // TabBar
            TabBar()
                .offset(y: -24)
                .background(
                    LinearGradient(colors: [Color("Background").opacity(0), Color("Background")], startPoint: .top, endPoint: .bottom)
                        .frame(height: 150)
                        .frame(maxHeight: .infinity, alignment: .bottom)
                        .allowsHitTesting(false)
                )
                .ignoresSafeArea()
                .offset(y: isOpen ? 300 : 0)
                .offset(y: show ? 200 : 0)
            
            // Menu Button - Only show when not in music player
            if !isInMusicPlayer {
                button.view()
                    .frame(width: 44, height: 44)
                    .mask(Circle())
                    .shadow(color: Color("Shadow").opacity(0.2), radius: 5, x: 0, y: 5)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    .padding()
                    .padding(.top, -23)
                    .offset(x: isOpen ? 216 : 0)
                    .onTapGesture {
                        try? button.setInput("isOpen", value: isOpen)
                        withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                            isOpen.toggle()
                        }
                    }
                    .onChange(of: isOpen) { newValue in
                        if newValue {
                            UIApplication.shared.setStatusBarStyle(.lightContent, animated: true)
                        } else {
                            UIApplication.shared.setStatusBarStyle(.darkContent, animated: true)
                        }
                    }
            }
        }
    }
}

// Add this environment key
private struct IsInMusicPlayerKey: EnvironmentKey {
    static let defaultValue: Binding<Bool> = .constant(false)
}

extension EnvironmentValues {
    var isInMusicPlayer: Binding<Bool> {
        get { self[IsInMusicPlayerKey.self] }
        set { self[IsInMusicPlayerKey.self] = newValue }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
