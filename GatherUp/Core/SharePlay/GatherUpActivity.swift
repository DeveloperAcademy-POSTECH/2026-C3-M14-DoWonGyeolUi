//
//  GatherUpActivity.swift
//  GatherUp
//
//  Created by 채유성 on 5/30/26.
//
//  SharePlay 세션 정의 및 실시간 통신 데이터 모델을 구성하는 파일

import Foundation
import GroupActivities

// 로비, 인트로, 인게임을 모두 커버할 수 있는 통합 SharePlay 통신 데이터 프로토콜
struct GatherUpState: Codable {
    
    // 게임 및 라우팅 진행 단계를 제어하기 위한 세션 상태 열거형
    enum Status: String, Codable {
        case lobby       // 대기실 단계
        case intro       // 인트로 및 규칙 설명 단계
        case playing     // 본 게임 (판뒤집기) 단계
        case ended       // 스코어보드 종료 단계
    }
    
    var currentStatus: Status       // 현재 게임의 진행 상태 (.lobby, .intro, .playing, .ended)
    var flippedTileID: UUID?        // 방금 뒤집힌 타일의 고유 ID (실시간 단발성 이벤트)
    var redScore: Int               // 홍팀 실시간 점수 (로비 단계에서는 기존 프로토타입의 count 역할을 대행)
    var blueScore: Int              // 청팀 실시간 점수
    var initialTiles: [GameTile]?   // 인게임 진입 혹은 중간 진입자를 위한 전체 타일 레이아웃 맵 데이터 원본
    var lobbyState: LobbyState?     // 로비 내부 상태. 슬롯 배열과 관전자 배열을 포함함
}

// SharePlay Activity 정의
// FaceTime 통화 레이어 위에서 우리 앱의 고유 세션을 식별하고 제어하는 GroupActivity 명세서
struct GatherUpActivity: GroupActivity {
    
    // 앱의 고유 활동을 식별하기 위한 bundle identifier
    static let activityIdentifier = "com.c3.team14.gatherup.shareplay"
    
    // FaceTime 초대 배너 및 시스템 UI에 노출될 쉐어플레이 metadata 설정
    var metadata: GroupActivityMetadata {
        var metadata = GroupActivityMetadata()
        
        // 메인 타이틀
        metadata.title = "모여라!"
        
        // 서브 설명문
        metadata.subtitle = "게임에 참여하세요"
        
        // SharePlay 활동의 대분류 유형 설정 (일반 멀티플레이어 앱/게임에 사용되는 .generic 사용)
        metadata.type = .generic
        return metadata
    }
}
struct LobbyJoinRequest: Codable {
    let player: LobbyPlayer
}
