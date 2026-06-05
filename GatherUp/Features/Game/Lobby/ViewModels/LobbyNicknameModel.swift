//
//  LobbyNicknameModel.swift
//  GatherUp
//
//  Created by Erin Yaebin Kim on 6/5/26.
//

import SwiftUI

struct LobbyNicknameModel: View {
    var body: some View {
        
        func makeRandomNickname() -> String {
            //닉네임은 AI가 임의로 만든거예용..
            let adjectives = ["민첩한", "느긋한", "용감한", "재빠른", "깜찍한", "든든한"]
            let nouns = ["거북이", "토끼", "다람쥐", "고래", "병아리", "호랑이"]
            let number = Int.random(in: 10...99)
            
            let adjective = adjectives.randomElement() ?? "민첩한"
            let noun = nouns.randomElement() ?? "거북이"
            
            return "\(adjective)\(noun)\(number)"
        }
        
    }
}

#Preview {
    LobbyNicknameModel()
}
