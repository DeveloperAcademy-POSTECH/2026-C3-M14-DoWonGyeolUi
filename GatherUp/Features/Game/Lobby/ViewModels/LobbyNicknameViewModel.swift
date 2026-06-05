//
//  LobbyNicknameModel.swift
//  GatherUp
//
//  Created by Erin Yaebin Kim on 6/5/26.
//
import SwiftUI
import GroupActivities
internal import Combine


@MainActor
final class LobbyNicknameViewModel: ObservableObject {
    
    // TextField에 들어가는 닉네임
    @Published var nickname: String = ""
    
    init() {
        self.nickname = Self.makeRandomNickname()
    }
    
    //랜덤 닉네임 생성
    static func makeRandomNickname() -> String{
        let adjectives = ["민첩한", "느긋한", "용감한", "재빠른", "깜찍한", "든든한","날쌘", "침착한"]
        let nouns = ["거북이", "토끼", "다람쥐", "고래", "병아리", "호랑이", "펭귄", "상어"]
        let number = Int.random(in: 10...99)
        
        let adjective = adjectives.randomElement() ?? "민첩한"
        let noun = nouns.randomElement() ?? "거북이"
        
        return "\(adjective)\(noun)\(number)"
    }
    
    var confirmedNickname: String {
        let trimmed = nickname.trimmingCharacters(in: .whitespacesAndNewlines)
        
        if trimmed.isEmpty {
            return Self.makeRandomNickname()
        } else {
            return trimmed
        }
    }
}



