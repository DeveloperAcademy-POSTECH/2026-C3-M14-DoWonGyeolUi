//
//  LobbyView.swift
//  GatherUp
//
//  Created by 채유성 on 5/30/26.
//  게임 - 대기실 View
//

import GroupActivities
import SwiftUI

//MARK: - LoobyView
struct LobbyView: View {
    @ObservedObject var lobbyVM: LobbyViewModel
    
    var body: some View {
        ZStack {
            Color.bgAsset.ignoresSafeArea()
            
            HStack(spacing: 60) {
                VStack(alignment: .leading, spacing: 16) {
                    Text("대기실")
                        .font(.system(size: 40, weight: .black))
                    Text("팀원들이 모두 모이면\n게임 시작 버튼을 눌러주세요.")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(.gray)
                        .lineSpacing(6)
                }
                
                VStack(spacing: 20) {
                    Button(action: { lobbyVM.triggerGameStart() }) {
                        HStack(spacing: 12) {
                            Image(systemName: "play.fill")
                            Text("게임 시작")
                        }
                        //.font(.system(size: 22, weight: .bold))
                        .font(.custom("TmoneyRoundWind-ExtraBold", size: 22))
                        .foregroundColor(.white)
                        .frame(width: 220, height: 64)
                        .background(Color.orange)
                        .cornerRadius(16)
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .ignoresSafeArea()
        .navigationBarBackButtonHidden(true)
        .navigationBarHidden(true)
        
        .navigationDestination(isPresented: $lobbyVM.isGameStarted) {
            IntroView(
                predefinedTiles: lobbyVM.sharedTiles
            )
        }
        // 대기실 진입 시 시스템 화면을 진짜 90도 회전
        .onAppear {
            UIDevice.current.setValue(UIInterfaceOrientation.landscapeRight.rawValue, forKey: "orientation")
            if #available(iOS 16.0, *) {
                if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
                    let geometryUpdate = UIWindowScene.GeometryPreferences.iOS(interfaceOrientations: .landscapeRight)
                    windowScene.requestGeometryUpdate(geometryUpdate)
                }
            }
        }
    }
}

//MARK: - Lobby Sections

//MARK: - Components


//MARK: - Preview
#Preview(traits: .landscapeRight) {
    LobbyView(lobbyVM: LobbyViewModel())
        //.previewInterfaceOrientation(.landscapeLeft)
}
