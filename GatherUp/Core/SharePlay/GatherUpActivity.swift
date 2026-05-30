//
//  GatherUpActivity.swift
//  GatherUp
//
//  Created by 채유성 on 5/30/26.
//
//  SharePlay 세션 정의 및 실시간 통신 데이터 모델을 구성하는 파일

import Foundation
import GroupActivities

// SharePlay 통신 데이터 프로토콜
struct GatherUpState: Codable {
    
    // 버튼 누르면 count 올라가도록 하기 위한 변수
    var count: Int // TODO: 추후 판뒤집기 게임 구현 시 삭제 후 다른 변수로 변경해야함
}

// SharePlay Activity 정의
// FaceTime 통화 레이어 위에서 우리 앱의 고유 세션을 식별하고 제어하는 GroupActivity 명세서
struct GatherUpActivity: GroupActivity {
    
    // 앱의 고유 활동을 식별하기 위한 bundle identifier)
    static let activityIdentifier = "com.c3.team14.gatherup.shareplay"

    // FaceTime 초대 배너 및 시스템 UI에 노출될 쉐어플레이 metadata 설정
    var metadata: GroupActivityMetadata {
        var metadata = GroupActivityMetadata()
        
        // 메인 타이틀
        metadata.title = "모여라!"
        
        // 서브 설명문
        metadata.subtitle = "게임에 참여하세요" // TODO: 추후 데이터 변경 예정
        
        // SharePlay 활동의 대분류 유형 설정 (일반 멀티플레이어 앱/게임에 사용되는 .generic 사용)
        metadata.type = .generic
        return metadata
    }
}
