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
    
    private let redPlayers = [
        Player(name: "도원결의", team: .red, isConnected: true),
        Player(name: "", team: .red, isConnected: false)
    ]
    private let bluePlayers = [
        Player(name: "코뮤니케이쇼온", team: .blue, isConnected: true),
        Player(name: "", team: .blue, isConnected: false)
    ]
    
    var body: some View {
        
        ZStack {
            
            Image("LobbyBG")
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
            Rectangle()
                    .fill(Color("sand_06").opacity(0.2))
                    .frame(width: 6)
                    .frame(maxHeight: .infinity)
            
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
            
            
            VStack(spacing: 8){
                
                topBar
                Spacer()
                bottomBar
            }
            
            //팀카드
            HStack(spacing: 0){
                TeamCard(
                    teamName: "홍팀",
                    teamColor: Color("red_05"),
                    teamBG: Color("red_01"),
                    avatarBG: Color("red_03"),
                    players: redPlayers,
                    cardWidth: 340,
                    cardHeight: 236,
                    avatarSize: 115,
                    nameSize: 16,
                    nicknameColor: Color("red_05")
                )
                
                
                Text("VS")
                    .font(.custom("TmoneyRoundWind-ExtraBold", size: 40))
                    .foregroundColor(Color("sand_08"))
                    .kerning(-2.0)
                //자간 줄여야함
                
                TeamCard(
                    teamName: "청팀",
                    teamColor: Color("blue_05"),
                    teamBG: Color("blue_01"),
                    avatarBG: Color("blue_03"),
                    players: bluePlayers,
                    cardWidth: 340,
                    cardHeight: 236,
                    avatarSize: 115,
                    nameSize: 16,
                    nicknameColor: Color("blue_05")
                )
            }
        }
        .navigationBarBackButtonHidden(true)
        .navigationBarHidden(true)
    
        .navigationDestination(isPresented: $lobbyVM.isGameStarted) {
            IntroView(
                isHost: lobbyVM.isHost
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
        //.padding(.vertical)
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

//Player로 줄일까 싶기도 함
struct PlayerAvatar: View{
    let name: String
    let teamColor: Color
    let teamBG: Color
    let avatarBG: Color
    let avatarSize: CGFloat
    let nameSize: CGFloat
    let nicknameColor: Color
    let isConnected: Bool
    
    var body: some View{
        VStack(spacing: 10){
            ZStack{
                Circle()
                    .fill(avatarBG)
                    .frame(width: avatarSize, height: avatarSize)
                
                //캐릭터 이미지 삽입
            }
            
            Text(isConnected ? name : "대기중")
                .font(.custom("TmoneyRoundWind-ExtraBold", size: 12))
                .foregroundColor(nicknameColor)
        }
        .opacity(isConnected ? 1.0 : 0.35)
    }
}

struct TeamCard: View {
    let teamName: String
    let teamColor: Color
    let teamBG: Color
    let avatarBG: Color
    let players: [Player]
    let cardWidth: CGFloat
    let cardHeight: CGFloat
    let avatarSize: CGFloat
    let nameSize: CGFloat
    let nicknameColor: Color
    
    var body: some View {
        VStack(spacing: cardHeight * 0.06){
            Text(teamName)
                .font(.custom("TmoneyRoundWind-ExtraBold", size: 16))
                .foregroundStyle(teamColor)
                .frame(width: 84, height: 36)
                .background(.white)
                .clipShape(
                    RoundedRectangle(cornerRadius: 34, style: .continuous)
                )
            
            HStack(spacing: cardWidth * 0.08){
                ForEach(players){ player in
                    PlayerAvatar(
                        name: player.name,
                        teamColor: teamColor,
                        teamBG: teamBG,
                        avatarBG: avatarBG,
                        avatarSize: avatarSize,
                        nameSize: nameSize,
                        nicknameColor: nicknameColor,
                        isConnected: player.isConnected
                    )
                }
            }
        }
        .frame(width: cardWidth, height: cardHeight)
        .background(teamBG.opacity(0.80))
        .clipShape(
            RoundedRectangle(cornerRadius: 34, style: .continuous)
        )
        .shadow(color: .black.opacity(0.08), radius: 8, y: 4)
        
    }
}
//MARK: - Colors

extension Color{
    static let LobbyBG = Color("sand_02")
    static let lobbyTitleBG = Color(hex: "E5D8A5")
    
    static let redTeam = Color("red_02")
    static let redTeamBG = Color("red_01")
    
    static let blueTeam = Color("blue_02")
    static let blueTeamBG = Color("blue_01")
    
    //static let teamBG = Color()
    
    
}
//MARK: - Preview
#Preview(traits: .landscapeRight) {
    LobbyView(lobbyVM: LobbyViewModel())
    //.previewInterfaceOrientation(.landscapeLeft)
}
