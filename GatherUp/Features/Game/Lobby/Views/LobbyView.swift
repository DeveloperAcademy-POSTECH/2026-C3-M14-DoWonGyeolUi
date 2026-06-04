//
//  LobbyView.swift
//  GatherUp
//
//  Created by 채유성 on 5/30/26.
//  게임 - 대기실 View
//

import GroupActivities
import SwiftUI

//MARK: - LobbyView
struct LobbyView: View {
    @ObservedObject var lobbyVM: LobbyViewModel
    
    var body: some View {
        
        
        ZStack {
            Color.LobbyBG.ignoresSafeArea()
            
            //나중에 컴포넌트(LobbyTitle로 뺴기)
            VStack{
                Text("대기실")
                    .font(.custom("TmoneyRoundWind-ExtraBold", size: 20))
                    .foregroundColor(Color.orange08) //색상 시스템으로 수정해야 함
                    .frame(width: 152, height: 50)
                    .background(Color.lobbyTitleBG)
                    .clipShape(
                        UnevenRoundedRectangle(
                            bottomLeadingRadius: 24,
                            bottomTrailingRadius: 24
                        )
                    )
                
                Spacer(minLength: 8)
                
                
            }
            
                
                
                
                Spacer()
                //PlayerProfile
                VStack(spacing: 8){
                    ZStack{
                        Circle()
                            .fill(.pink) //avatarBG
                            .frame(width: 115, height: 115)
                        
                        //캐릭터 이미지 삽입
                    }
                    
                    Text("팀원 1")
                        .font(.custom("TmoneyRoundWind-ExtraBold", size: 16))
                        .foregroundColor(.red05)
                }
                
                Spacer()
                
                
            }
            
        }
        //.ignoresSafeArea()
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

private extension LobbyView{
    var topBar: some View{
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
        .padding(.top)
    }
    
    var bottomBar: some View{
        HStack(spacing: 60) {
            //관전인원
            HStack{
                Button(action: { lobbyVM.triggerGameStart() }) {
                    HStack(spacing: 8) {
                        Image(systemName: "person.3.fill")
                        //play.circle, play.circle.fill, play.fill
                        
                        //이후 인원 수로 대체
                        Text("+3")
                    }
                    //.font(.system(size: 22, weight: .bold))
                    .font(.custom("TmoneyRoundWind-ExtraBold", size: 16))
                    .foregroundColor(.brown) //커스텀 컬러 지정
                    //.frame(width: 125, height: 48)
                    //.background(Color.orange)
                    //.cornerRadius(16)
                }
            }
            Spacer()
            
            HStack(spacing: 10){
                Button(action: { lobbyVM.triggerGameStart() }) {
                    HStack(spacing: 8) {
                        Image(systemName: "plus.circle.fill")
                        //play.circle, play.circle.fill, play.fill
                        Text("초대하기")
                    }
                    //.font(.system(size: 22, weight: .bold))
                    .font(.custom("TmoneyRoundWind-ExtraBold", size: 16))
                    .foregroundColor(Color.orange08)
                    .frame(width: 125, height: 48)
                    .background(Color(hex: "F9D68F"))
                    .cornerRadius(16)
                }
                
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
                    .background(Color.orange05)
                    .cornerRadius(16)
                }
            }
            
        }
        .padding(.horizontal, 60)
        .padding(.vertical)
        //.frame(maxWidth: .infinity, maxHeight: .infinity)
        
    }
}
//MARK: - Components

struct CircleIconButton: View{
    let systemName: String
    let action: () -> Void
    
    var body: some View{
        Button(action: action){
            Image(systemName: systemName)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(Color.orange08) //컬러 수정하기
                .frame(width: 42, height: 42)
                .background(Color(.white)) //컬러 수정하기
                .cornerRadius(20)
                .clipShape(Circle())
        }
    }
}


struct PlayerAvatar: View{
    let name: String
    let teamColor: Color
    let avatarBG: Color
    let avatarSize: CGFloat
    let nameSize: CGFloat
    
    var body: some View{
        VStack(spacing: 8){
            ZStack{
                Circle()
                    .fill(avatarBG)
                    .frame(width: avatarSize, height: avatarSize)
                
                //캐릭터 이미지 삽입
            }
            
            Text(name)
                .font(.custom("TmoneyRoundWind-ExtraBold", size: 16))
                .foregroundColor(.red05)
        }
    }
}

struct TeamCard: View {
    let teamName: String
    let teamColor: Color
    let avatarBG: Color
    let players: [Player]
    let cardWidth: CGFloat
    let cardHeight: CGFloat
    //let avatarSize: CGFloat
    //let nameSize: CGFloat
    
    var body: some View {
        VStack(spacing: cardHeight * 0.08){
            Text(teamName)
                .font(.custom("TmoneyRoundWind-ExtraBold", size: 16))
                .foregroundStyle(teamColor)
            HStack(spacing: cardWidth*0.08){
                ForEach(players){ player in
                    PlayerAvatar(
                        name: player.name,
                        teamColor: teamColor,
                        avatarBG: avatarBG,
                        avatarSize: avatarSize,
                        nameSize: nameSize
                    )
                }
            }
            .frame(width: cardWidth, height: cardHeight)
            .background(Color.redTeam.opacity(0.92))
            //.background(Color.white.opacity(0.92))
            .clipShape(
                RoundedRectangle(cornerRadius: 34, style: .continuous)
            )
            .shadow(color: .black.opacity(0.08), radius: 8, y: 4)
        }
    }
}
//MARK: - Colors

extension Color{
    static let LobbyBG = Color("sand_02")
    static let lobbyTitleBG = Color(hex: "E5D8A5")
    static let redTeam = Color("red_02")
    static let redTeamBG = Color("red_01")
}
//MARK: - Preview
#Preview(traits: .landscapeRight) {
    LobbyView(lobbyVM: LobbyViewModel())
    //.previewInterfaceOrientation(.landscapeLeft)
}
