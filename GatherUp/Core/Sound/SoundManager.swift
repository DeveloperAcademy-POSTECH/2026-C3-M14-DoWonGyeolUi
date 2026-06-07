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
                options: [.mixWithOthers]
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
    func playSound(name: String, ext: String, loop: Bool = false) { // 음원 이름, 확장자, 반복 여부
        
        // 음소거 체크
        guard !isMuted else { return }
        
        // 오디오 정보를 변수에 저장
        self.lastPlayedName = name
        self.lastPlayedExt = ext
        self.lastPlayedLoop = loop
        
        // Bundle.main.url 코드를 통해 앱 파일 목록에서 음원 파일 경로 찾기
        guard let url = Bundle.main.url(forResource: name, withExtension: ext) // 활용시 적절하게 바꿔서 사용
        else {
            return
        }
        
        do {
            // 오디오 세션 설정 시작
            let session = AVAudioSession.sharedInstance()
            
            // 옵션 설정 (다른 앱 소리와 섟기 허용, 블루투스 허용)
            let sessionOptions: AVAudioSession.CategoryOptions = [.mixWithOthers, .allowBluetoothHFP, .allowBluetoothA2DP]
            
            // 카테고리 설정 : 재생 & 녹음 동시에 가능하도록 설정 (이 코드가 없으면 배경음이 스피커로 흘러나올 경우 input 인식이 안됨)
            // 현재는 재생 기능만 사용하여 .playAndRecord대신 .playback을 사용해도 되지만, 확장성을 위해 .playAndRecord로 작성해둠
            try session.setCategory(.playAndRecord, mode: .default, options: sessionOptions)
            try session.setActive(true) // 세션 활성화
            
            
            // 플레이어 설정 & 재생
            player = try AVAudioPlayer(contentsOf: url)
            player?.numberOfLoops = loop ? -1 : 0 // loop가 true일 경우 무한 반복(-1), 아니면 한번만 재생(0)
            player?.prepareToPlay() // 음원을 미리 로드하여 자연스럽게 재생
            player?.play() // 재생 시작
        }
        catch { // 예외처리
            print("사운드 설정 오류: \(error)")
        }
    }
}


