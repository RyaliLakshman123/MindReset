//
//  SwipeCard.swift
//  Mind Reset
//
//  Created by Sameer Nikhil on 05/07/25.
//

import Foundation
import SwiftUI

struct SwipeCard: Identifiable, Hashable {
    var id: UUID = .init()
    var title: String
    var subtitle: String
    var image: String
    var icons: String
}

// swiping cards
var swipeList: [SwipeCard] = [
    SwipeCard(title: "Relaxing Meditation", subtitle: "10 Audio Series", image: "MountainSmoke", icons: "shuffle, headphones"),
    SwipeCard(title: "Breathe Well", subtitle: "10 Audio Series", image: "breath", icons: "shuffle, headphones"),
    SwipeCard(title: "Soul Ease", subtitle: "10 Audio Series", image: "Soulease", icons: "shuffle, headphones"),
    SwipeCard(title: "Zen Space", subtitle: "10 Audio Series", image: "zenspace", icons: "shuffle, headphones")
]
