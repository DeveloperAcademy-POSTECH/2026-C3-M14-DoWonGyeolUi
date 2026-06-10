//
//  SoundManager.swift
//  GatherUp
//
//  Created by 채유성 on 6/4/26.
//
//  BGM 재생 관리 파일
import AVFoundation
import SwiftUI

@Observable
final class SoundManager {
    
    // 앱 전체에서 하나의 인스턴스만 공유해서 사용하기 위한 싱글톤 패턴
    static let instance = SoundManager()
    
    // 음소거 여부를 판단하는 bool 변수
    var isMuted = false
    
    // 오디오 플레이어 객체 (소리 재생하는 역할)
    var player: AVAudioPlayer?
    
    private var lastPlayedName: String? // 음원 이름
    private var lastPlayedExt: String? // 음원 확장자
    private var lastPlayedLoop: Bool = false // 음원 반복 여부
    
    private init() {
        configureAudioSession() // 오디오 세션을 한번만 설정
    }
    
    private func configureAudioSession() {
        
        do {
            let session = AVAudioSession.sharedInstance()
            
            try session.setCategory(
                .playAndRecord,
                mode: .default,
                options: [.mixWithOthers,
                          .allowBluetoothHFP,
                          .allowBluetoothA2DP
                ]
            )
            
            try session.setActive(true)
            
        } catch {
            print(error)
        }
    }
    
    // 음소거 토글 함수 (누르면 음소거되는 기능)
    func toggleMute() {
        isMuted.toggle()
        
        if isMuted {
            player?.stop()
        } else {
            guard let name = lastPlayedName,
                  let ext = lastPlayedExt else {
                return
            }
            
            playSound(
                name: name,
                ext: ext,
                loop: lastPlayedLoop
            )
        }
    }
    
    // 사운드 재생 함수
    func playSound(
        name: String,
        ext: String,
        loop: Bool = false
    ) {
        
        self.lastPlayedName = name
        self.lastPlayedExt = ext
        self.lastPlayedLoop = loop
        
        guard !isMuted else { return }
        
        guard let url = Bundle.main.url(
            forResource: name,
            withExtension: ext
        ) else {
            return
        }
        
        do {
            player?.stop()
            player = try AVAudioPlayer(contentsOf: url)
            player?.numberOfLoops = loop ? -1 : 0
            player?.prepareToPlay()
            player?.play()
            
        } catch {
            print("사운드 설정 오류:", error)
        }
    }
    
    func pauseSound() {
        player?.stop()
    }
}


