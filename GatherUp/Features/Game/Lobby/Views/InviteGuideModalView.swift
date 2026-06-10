//
//  inviteGuideModal.swift
//  GatherUp
//
//  Created by Erin Yaebin Kim on 6/10/26.
//

import SwiftUI

// MARK: LobbyView에 추가해야할 부분
//이 화면에서만 잠깐 열고 닫는 UI 상태이기에 State사용

//struct LobbyView: View {
//    @ObservedObject var lobbyVM: LobbyViewModel
//    
//    // 음소거 여부를 불러오기 위한 상태 변수
//    @State private var soundManager = SoundManager.instance
//    
//    // 초대 방법 모달 표시 여부
//    @State private var isInviteGuidePresented = false
//
////    var body: some View {
////        ...
////    }
//}

struct InviteGuideModalView: View {
    let onClose: () -> Void
    
    var body: some View {
        VStack(spacing: 24){
            VStack(spacing: 16){
                Text("FaceTime에서\n친구를 초대해주세요")
                    .font(.custom("TmoneyRoundWind-ExtraBold", size: 24))
                    .foregroundColor(Color("orange_09"))
                    .multilineTextAlignment(.center)
                    .kerning(-1.2)
                    .lineSpacing(-2.0)
                
                Text("대기실에 인원을 추가하려면\nFaceTime 통화 화면에서 초대해야 해요.")
                    .font(.custom("TmoneyRoundWind-Regular", size: 16))
                    .foregroundColor(Color("orange_08"))
                    .multilineTextAlignment(.center)
                    .lineSpacing(2.0)
            }
            Button(action:{onClose()
            }){
                Text("닫기")
                    .font(.custom("TmoneyRoundWind-ExtraBold", size: 16))
                    .foregroundColor(Color("sand_01"))
                    .frame(width: 180, height: 48)
                    .background(Color("orange_05"))
                    .cornerRadius(8)
            }
        }
        .padding(.top, 24)
        .padding(.bottom, 20)
        .padding(.horizontal, 64)
        .background(Color("gray_01"))
        .clipShape(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
        )
    }
}

#Preview(traits: .landscapeRight) {
    ZStack {
            Color("sand_02")
                .ignoresSafeArea()
            
            Color.black
                .opacity(0.45)
                .ignoresSafeArea()
            
            InviteGuideModalView {
                print("닫기")
            }
        }
}

//MARK: LobbyView에서 해야할 수정사항
//닉네임과 모달이 동시에 뜨지 않으려면

//로비뷰 중앙에 배치
//if isInviteGuidePresented {
//    Color.black
//        .opacity(0.45)
//        .ignoresSafeArea()
//    
//    InviteGuideModalView {
//        isInviteGuidePresented = false
//    }
//    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
//}
