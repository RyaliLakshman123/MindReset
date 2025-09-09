//
//  Swipeablecarousel.swift
//  Mind Reset
//
//  Created by Sameer Nikhil on 04/07/25.
//

import SwiftUI

 struct OnboardingScreen: View {
    @State private var offsetX: CGFloat = 0
    @State private var didSwipe: Bool = false
    @State private var navigate = false

    let buttonWidth: CGFloat = UIScreen.main.bounds.width - 30
    let circleDiameter: CGFloat = 50

    var body: some View {
        if navigate {
            ContentView() //  main app content
        } else {
            ZStack {
                Image("meditate")
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()

                LinearGradient(gradient: Gradient(colors: [.black.opacity(0.6), .clear, .black.opacity(0.9)]),
                               startPoint: .top,
                               endPoint: .bottom)
                    .ignoresSafeArea()

                VStack {
                    Spacer()
                    
                    Text("Let Go.\nInhale Peace,\nExhale Stress.")
                        .font(.system(size: 34, weight: .bold))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.leading)
                        .padding(.horizontal, -190)
                        .padding(.top, -180)

                    Text(" Leave the stress behind. Breathe deeply. Let peace\n settle into every part of you. Inhale calm, exhale\n worry. Let go — not just for a moment, but \n for yourself.")
                        .font(.body)
                        .foregroundColor(.white.opacity(0.9))
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 20)
                        .padding(.bottom, 220)
                        .padding(.top, -70)

                    Spacer()

                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(Color.white.opacity(0.2))
                            .frame(height: 70)

                        Text("Swipe to Reset Your Mind")
                            .fontWeight(.bold)
                            .font(.system(size: 16))
                            .foregroundStyle(.white)
                            .padding(.leading, 125)
                            .opacity(1.0 - min(offsetX / (buttonWidth - 85.0), 1.0))

                        Capsule()
                            .fill(Color.white.opacity(0.9))
                            .frame(width: 85, height: 65)
                            .overlay(
                                HStack(spacing: 2) {
                                    Image(systemName: "chevron.right")
                                    Image(systemName: "chevron.right")
                                    Image(systemName: "chevron.right")
                                }
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(.black)
                            )
                            .offset(x: offsetX)
                            .animation(.spring(), value: offsetX)
                    }
                    .frame(width: buttonWidth)
                    .padding(.top, 40)
                    .gesture(
                        DragGesture()
                            .onChanged { value in
                                let maxOffset = buttonWidth - 85
                                offsetX = min(max(0, value.translation.width), maxOffset)
                            }
                            .onEnded { value in
                                let maxOffset = buttonWidth - 85
                                withAnimation(.easeInOut(duration: 0.3)) {
                                    if offsetX > maxOffset * 0.5 {
                                        offsetX = maxOffset
                                        didSwipe = true
                                    } else {
                                        offsetX = 0
                                    }
                                }
                            }
                    )
                    .onChange(of: didSwipe) { swiped in
                        if swiped {
                            withAnimation(.easeInOut(duration: 0.5)) {
                                navigate = true // ✅ trigger navigation
                            }
                        }
                    }
                }
            }
        }
    }
}

#Preview {
    OnboardingScreen()
}
