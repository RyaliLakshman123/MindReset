//
//  AudioManager.swift
//  Mind Reset
//
//  Created by Sameer Nikhil on 08/07/25.
//

import Foundation
import AVFoundation
import MediaPlayer
import UIKit

class AudioManager: NSObject, ObservableObject, AVAudioPlayerDelegate {
    static let shared = AudioManager()
    
    @Published private var player: AVAudioPlayer?
    @Published var songs: [Song] = []
    @Published var currentIndex: Int = 0
    @Published var isPlaying: Bool = false
    @Published var currentSong: Song?
    
    override init() {
        super.init()
        setupAudioSession()
        setupRemoteCommandCenter()
        setupNotifications()
        
        // Enable receiving remote control events
        UIApplication.shared.beginReceivingRemoteControlEvents()
    }
    
    // MARK: - Setup Audio Session
    private func setupAudioSession() {
        do {
            let audioSession = AVAudioSession.sharedInstance()
            // Use full type names
            try audioSession.setCategory(AVAudioSession.Category.playback,
                                       mode: AVAudioSession.Mode.default,
                                       options: [])
            try audioSession.setActive(true)
            print("✅ Audio session set up for background playback")
        } catch {
            print("❌ Audio session error: \(error.localizedDescription)")
        }
    }
    
    // MARK: - Notification Observers
    private func setupNotifications() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleInterruption),
            name: AVAudioSession.interruptionNotification,
            object: AVAudioSession.sharedInstance()
        )
        
        // Handle route changes (headphones plugged/unplugged)
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleRouteChange),
            name: AVAudioSession.routeChangeNotification,
            object: AVAudioSession.sharedInstance()
        )
    }
    
    @objc private func handleInterruption(notification: Notification) {
        guard let userInfo = notification.userInfo,
              let typeValue = userInfo[AVAudioSessionInterruptionTypeKey] as? UInt,
              let type = AVAudioSession.InterruptionType(rawValue: typeValue) else {
            return
        }
        
        switch type {
        case .began:
            // Interruption began, pause playback
            pause()
        case .ended:
            // Interruption ended, resume playback if needed
            guard let optionsValue = userInfo[AVAudioSessionInterruptionOptionKey] as? UInt else { return }
            let options = AVAudioSession.InterruptionOptions(rawValue: optionsValue)
            if options.contains(.shouldResume) {
                resume()
            }
        default:
            break
        }
    }
    
    @objc private func handleRouteChange(notification: Notification) {
        guard let userInfo = notification.userInfo,
              let reasonValue = userInfo[AVAudioSessionRouteChangeReasonKey] as? UInt,
              let reason = AVAudioSession.RouteChangeReason(rawValue: reasonValue) else {
            return
        }
        
        switch reason {
        case .oldDeviceUnavailable:
            // Headphones were unplugged, pause playback
            pause()
        default:
            break
        }
    }
    
    // MARK: - Play Playlist
    func playSongs(_ songs: [Song], startIndex: Int) {
        self.songs = songs
        self.currentIndex = startIndex
        playCurrentSong()
    }
    
    private func playCurrentSong() {
        guard currentIndex < songs.count else { return }
        let song = songs[currentIndex]
        currentSong = song
        
        guard let url = Bundle.main.url(forResource: song.audioFileName, withExtension: "mp3") else {
            print("❌ File not found: \(song.audioFileName).mp3")
            return
        }
        
        do {
            // Stop current player if exists
            player?.stop()
            
            // Create new player
            player = try AVAudioPlayer(contentsOf: url)
            player?.delegate = self
            player?.prepareToPlay()
            
            // Enable background playback
            player?.play()
            isPlaying = true
            
            // Update Now Playing Info immediately
            updateNowPlaying(song: song)
            
            print("▶️ Now playing: \(song.title)")
        } catch {
            print("❌ Audio playback failed: \(error.localizedDescription)")
        }
    }
    
    // MARK: - Now Playing Info (Enhanced)
    private func updateNowPlaying(song: Song) {
        var nowPlayingInfo = [String: Any]()
        
        nowPlayingInfo[MPMediaItemPropertyTitle] = song.title
        nowPlayingInfo[MPMediaItemPropertyArtist] = song.subtitle
        nowPlayingInfo[MPMediaItemPropertyAlbumTitle] = "Mind Reset"
        
        // Add artwork
        if let image = UIImage(named: song.imageName) {
            let artwork = MPMediaItemArtwork(boundsSize: image.size) { _ in
                return image
            }
            nowPlayingInfo[MPMediaItemPropertyArtwork] = artwork
        }
        
        // Add playback info
        if let player = player {
            nowPlayingInfo[MPMediaItemPropertyPlaybackDuration] = player.duration
            nowPlayingInfo[MPNowPlayingInfoPropertyElapsedPlaybackTime] = player.currentTime
            nowPlayingInfo[MPNowPlayingInfoPropertyPlaybackRate] = player.isPlaying ? 1.0 : 0.0
        }
        
        // Set the now playing info
        MPNowPlayingInfoCenter.default().nowPlayingInfo = nowPlayingInfo
    }
    
    // MARK: - Remote Control (Enhanced)
    private func setupRemoteCommandCenter() {
        let commandCenter = MPRemoteCommandCenter.shared()
        
        // Play command
        commandCenter.playCommand.isEnabled = true
        commandCenter.playCommand.addTarget { [weak self] _ in
            self?.resume()
            return .success
        }
        
        // Pause command
        commandCenter.pauseCommand.isEnabled = true
        commandCenter.pauseCommand.addTarget { [weak self] _ in
            self?.pause()
            return .success
        }
        
        // Next track
        commandCenter.nextTrackCommand.isEnabled = true
        commandCenter.nextTrackCommand.addTarget { [weak self] _ in
            self?.nextSong()
            return .success
        }
        
        // Previous track
        commandCenter.previousTrackCommand.isEnabled = true
        commandCenter.previousTrackCommand.addTarget { [weak self] _ in
            self?.previousSong()
            return .success
        }
        
        // Seek
        commandCenter.changePlaybackPositionCommand.isEnabled = true
        commandCenter.changePlaybackPositionCommand.addTarget { [weak self] event in
            if let event = event as? MPChangePlaybackPositionCommandEvent {
                self?.player?.currentTime = event.positionTime
                if let song = self?.currentSong {
                    self?.updateNowPlaying(song: song)
                }
            }
            return .success
        }
    }
    
    // MARK: - Playback Controls
    func pause() {
        player?.pause()
        isPlaying = false
        if let song = currentSong {
            updateNowPlaying(song: song)
        }
    }
    
    func resume() {
        player?.play()
        isPlaying = true
        if let song = currentSong {
            updateNowPlaying(song: song)
        }
    }
    
    func togglePlayPause() {
        if isPlaying {
            pause()
        } else {
            resume()
        }
    }
    
    func nextSong() {
        guard currentIndex + 1 < songs.count else {
            // Loop back to first song
            currentIndex = 0
            playCurrentSong()
            return
        }
        currentIndex += 1
        playCurrentSong()
    }
    
    func previousSong() {
        guard currentIndex > 0 else {
            // Go to last song
            currentIndex = songs.count - 1
            playCurrentSong()
            return
        }
        currentIndex -= 1
        playCurrentSong()
    }
    
    // MARK: - AVAudioPlayerDelegate
    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        if flag {
            nextSong()
        }
    }
    
    func audioPlayerDecodeErrorDidOccur(_ player: AVAudioPlayer, error: Error?) {
        print("❌ Audio decode error: \(error?.localizedDescription ?? "Unknown error")")
    }
}

// MARK: - Placeholder Song
extension Song {
    static let placeholder = Song(
        title: "Unknown",
        subtitle: "Mind Reset",
        imageName: "default",
        audioFileName: "placeholder"
    )
}
