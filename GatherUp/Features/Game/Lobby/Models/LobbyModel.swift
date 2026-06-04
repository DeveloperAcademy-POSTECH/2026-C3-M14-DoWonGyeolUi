//
//  LobbyModel.swift
//  GatherUp
//
//  Created by Junbeom Kim on 6/4/26.
//
// 해당 파일의 모든 인스턴스는 sharePlayManager을 통해 상태가 공유되어야 함. Codable이 붙는 이유.

import Foundation

struct LobbyPlayer: Codable {
    
    let id: UUID
    let nickname: String
}

struct LobbySpectator: Codable {
    let id: UUID
}

struct allParticipant: Codable {
    var players: [LobbyPlayer]?
    var spectators: [LobbySpectator]?
}

enum TeamState: String, Codable {
    
    case red
    case blue
}

struct LobbySlot: Codable, Identifiable {
    
    let id: Int
    let team: TeamState
    var player: LobbyPlayer?
    var isEmpty: Bool {
        return player == nil
    }
}

struct LobbyState :Codable {
    
    var slots: [LobbySlot]
    //플레이어는 LobbySlot이 들고 있기 때문에 필요하지 않음.
    var spectators: [LobbySpectator]
    
    //모든 슬롯에 참가자가 존재하는지 검사.
    var isFull: Bool {
        return slots.allSatisfy {!$0.isEmpty}
    }
    
    var canInvite: Bool {
        return !isFull
    }
    
    var canStartGame: Bool {
        return isFull
    }
    
}
// LobbyState.initial로 네 슬롯이 찬 초기 상태를 호출할 수 있음.
extension LobbyState {
    
    static let initial = LobbyState(
        slots: [
            LobbySlot(id: 1, team: .red, player: nil),
            LobbySlot(id: 2, team: .red, player: nil),
            LobbySlot(id: 3, team: .blue, player: nil),
            LobbySlot(id: 4, team: .blue, player: nil)
        ],
        spectators: []
    )
    
    //로비에 유저가 들어왔을 때 자동으로 슬롯에 배정하는 함수.
    mutating func addPlayer(_ player: LobbyPlayer) {
        // 해당 플레이어가 이미 슬롯에 들어와 있나?
        guard !slots.contains(where :{ slot in slot.player?.id == player.id})
        else {return}
        guard !isFull
        else {return}
        //남아 있는 슬롯 중, 첫 번째 인덱스에 그 플레이어 아이디를 저장해라.
        guard let emptySlot = slots.firstIndex(where: {$0.isEmpty})
        else{return}
        
        slots[emptySlot].player = player
    }
    mutating func addSpectator(_ spectator: LobbySpectator) {
        guard !spectators.contains(where: {$0.id == spectator.id}) else{return}
            spectators.append(spectator)
    }
}


// 이 함수가 실행되었을 때 (닉네임 설정 버튼이 트리거)

// 플레이어랑 관전자는 어떻게 구분하지? 음....
// 2. 이미 있다면 종료
// 3. 빈 슬롯이 있는가?
// 4. 빈 슬롯이 없다면 종료
// 5. 빈 슬롯이 있다면 해당 슬롯의 player에 LobbyPlayer를 할당


