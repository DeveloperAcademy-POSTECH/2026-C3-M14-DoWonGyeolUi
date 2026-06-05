//
//  LobbyNickname.swift
//  GatherUp
//
//  Created by Erin Yaebin Kim on 6/5/26.
//

import SwiftUI

struct LobbyNicknameView: View {
    @ObservedObject var lobbyVM: LobbyViewModel
    @StateObject private var nicknameVM = LobbyNicknameViewModel()
    
    var body: some View {
        VStack(spacing: 24){
            VStack(spacing: 12){
                Text("닉네임을 설정하라!")
                    .font(.custom("TmoneyRoundWind-ExtraBold", size: 24))
                    .foregroundColor(Color("sand_09"))
                    .kerning(-2.0)
                
                TextField("닉네임을 설정해주세요", text: $nicknameVM.nickname)
                    .font(.custom("TmoneyRoundWind-ExtraBold", size: 16))
                    .foregroundColor(Color("sand_08"))
                    .padding(.horizontal, 16)
                    .frame(width: 300, height: 48)
                    .background(Color("sand_01"))
                    .overlay(
                        RoundedRectangle(cornerRadius: 6)
                            .stroke(
                                nicknameVM.showEmptyNameError ? Color("red_05") : Color.gray.opacity(0.35), lineWidth: 2
                            )
                    )
                    .clipShape(
                        RoundedRectangle(cornerRadius: 6)
                    )
                    .onChange(of: nicknameVM.nickname){
                        nicknameVM.clearErrorIfNeeded()
                    }
                if nicknameVM.showEmptyNameError{
                    Text("닉네임을 입력해주세요")
                        .font(.custom("TmoneyRoundWind-ExtraBold", size: 10))
                        .foregroundColor(Color("red_05"))
                        .opacity(nicknameVM.showEmptyNameError ? 1.0 : 0.0)
                }
            }
            
            Button(action: {
                //닉네임이 정상이라면, 모델에 넘겨서 로비에 등록
                //confirm 함수 안에서 빈 값 검사 후 성공 시 confirmedName 넘김
//                nicknameVM.confirm { confirmedName in
//                    lobbyVM.confirmNickname(confirmedName)
            }) {
                Text("설정 완료")
                    .font(.custom("TmoneyRoundWind-ExtraBold", size: 16))
                    .foregroundColor(Color("sand_01"))
                    .frame(width: 125, height: 42)
                    .background(Color.orange05)
                    .cornerRadius(8)
            }
            
        }
        .frame(width: 378, height: 218)
        .background(Color(hex: "F5F5F5"))
        .clipShape(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
        )
    }
}


#Preview(traits: .landscapeRight){
    LobbyNicknameView(lobbyVM: LobbyViewModel())
}

// MARK: 설정버튼 action 주석 해제 시 - LobbyViewModel에 있어야 하는 함수

//func confirmNickname(_ nickname: String) {
//    guard let session = manager.currentSession else { return }
//    
//    let myID = session.localParticipant.id
//    
//    let player = LobbyPlayer(
//        id: myID,
//        nickname: nickname
//    )
//    
//    if let index = lobbyState.slots.firstIndex(where: { $0.player == nil }) {
//        lobbyState.slots[index].player = player
//    }
//    
//    isNicknameInputPresented = false
//    
//    let packet = GatherUpState(
//        currentStatus: .lobby,
//        flippedTileID: nil,
//        redScore: 0,
//        blueScore: 0,
//        initialTiles: nil,
//        lobbyState: lobbyState
//    )
//    
//    SharePlayManager.shared.send(packet)
//}

// MARK: LobbyView에서 dim+모달 띄우려면
//로비뷰의 가장 바깥 Zstack안에 가장 마지막 레이어로 아래 코드 추가
//if lobbyVM.isNicknameInputPresented {
//    Color.black
//        .opacity(0.45)
//        .ignoresSafeArea()
//    
//    VStack {
//        Spacer()
//            .frame(height: 92)
//        
//        LobbyNicknameView(lobbyVM: lobbyVM)
//        
//        Spacer()
//            .frame(height: 92)
//    }
//    .frame(maxWidth: .infinity, maxHeight: .infinity)
//}
