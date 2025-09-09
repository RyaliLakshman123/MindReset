//
//  Song.swift
//  Mind Reset
//
//  Created by Sameer Nikhil on 05/07/25.
//

import Foundation

struct Song: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
    let imageName: String
    let audioFileName: String
    var backgroundImage: String? = nil // Optional background image
}

