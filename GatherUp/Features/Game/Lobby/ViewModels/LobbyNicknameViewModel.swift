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
    @Published var nickname: String //= ""
    @Published var showEmptyNameError: Bool = false
    
    //뷰 뜨는 순간 텍스트필드에 랜덤닉네임 들어가도록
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
    
    //사용자가 입력한 닉네임 앞뒤의 공백과 줄바꿈을 제거
    var trimmedNickname: String{
        nickname.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    //공백을 제거한 닉네임이 비어있는지 확인
    var isNicknameEmpty: Bool{
        trimmedNickname.isEmpty
    }
    
    
    //사용자가 '설정 완료' 버튼 누를 시 실행되는 검증 함수, 닉네임 확정
    func confirm(onSuccess: (String)-> Void) {
        if isNicknameEmpty{
            showEmptyNameError = true
            return
        }
        showEmptyNameError = false
        onSuccess(trimmedNickname)
    }
    //버튼 클릭 -> 닉네임 비었는지 확인 -> 비어 있으면 에러 표시 -> 비어있지 않으면 에러 제거 -> 정리된 닉네임 lobbyViewModel로 전달
    
    //사용자가 빈네임으로 설정완료 누를 시 빨간 테두리 뜸
    //다시 닉네임을 입력하기 시작하면 에러 표시를 자동으로 없애준다. => TextField .onChange
    func clearErrorIfNeeded(){
        if !isNicknameEmpty{
            showEmptyNameError = false
        }
    }
}



