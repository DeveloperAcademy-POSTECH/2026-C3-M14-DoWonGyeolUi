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
            
            //나중에 컴포넌트(LobbyTitle로 뺴기)
            VStack{
                Text("대기실")
                    .font(.custom("TmoneyRoundWind-ExtraBold", size: 20))
                    .foregroundColor(Color(.gray)) //색상 시스템으로 수정해야 함
                    .frame(width: 152, height: 50)
                    .background(Color(.secondarySystemBackground))
                    .clipShape(
                        UnevenRoundedRectangle(
                            bottomLeadingRadius: 24,
                            bottomTrailingRadius: 24
                        )
                    )
                
                Spacer()
            }
            
            VStack {
                //Card
                
                //var topBar some View{}
                HStack{
                    CircleIconButton(systemName: "chevron.left"){
                        print("Back tapped") //메인화면으로 이동으로 수정해야함
                    }
                    Spacer()
                    
                    CircleIconButton(systemName: "speaker.wave.2.fill"){
                        print("Mute tapped")
                    }
                    //누를 시 음소거로 바뀌도록 수정해야함 "speaker.slash.fill"
                    //speaker.wave.2.fill
                }
                .padding(.horizontal, 60)//48, 56 중에 고민 이 나으려나
                .padding(.top, 20)
                
                Spacer()
            }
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
                        HStack(spacing: 8) {
                            Image(systemName: "play.fill")
                            //play.circle, play.circle.fill, play.fill
                            Text("게임 시작")
                        }
                        //.font(.system(size: 22, weight: .bold))
                        .font(.custom("TmoneyRoundWind-ExtraBold", size: 16))
                        .foregroundColor(.white)
                        .frame(width: 125, height: 48)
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

struct CircleIconButton: View{
    let systemName: String
    let action: () -> Void
    
    var body: some View{
        Button(action: action){
            Image(systemName: systemName)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.brown) //컬러 수정하기
                .frame(width: 42, height: 42)
                .background(Color(.white)) //컬러 수정하기
                .cornerRadius(20)
                .clipShape(Circle())
        }
    }
}
//struct TeamCard: View {
//    let teamName: String
//    let teamColor: Color
//    let avatarColor: Color
//    let players: [Player]
//    let cardWidth: CGFloat
//    let cardHeight: CGFloat
//    
//    var body: some View {
//        
//        VStack{
//            Text("Team Card")
//            HStack{
//                ForEach(players){ player in
//                    PlayerAvatar(
//                        name: player.name,
//                        teamColor: teamColor,
//                        avatarColor
//                    )
//                }
//            }
//        }
//        
//    }
//}

struct Player: View{
    let Name: String
    let teamColor: Color
    let avatarColor: Color
    let avatarSize: CGFloat
    let nameSize: CGFloat
    
    var body: some View{
        VStack{
            ZStack{
                Circle()
            }
        }
    }
}

//MARK: - Colors

extension Color{
    
    static let redTeam = Color("red_01")
}
//MARK: - Preview
#Preview(traits: .landscapeRight) {
    LobbyView(lobbyVM: LobbyViewModel())
        //.previewInterfaceOrientation(.landscapeLeft)
}
