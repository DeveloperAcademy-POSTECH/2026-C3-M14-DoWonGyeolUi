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
    @State private var isInviteGuidePresented = false
    
    // 음소거 여부를 불러오기 위한 상태 변수
    @State private var soundManager = SoundManager.instance
    private var myID: UUID? {
        previewMyID ?? SharePlayManager.shared.currentSession?.localParticipant.id
    }
    var previewMyID: UUID? = nil
    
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
            
            //팀 영역
            HStack(spacing: 0){
                LobbyTeamArea(
                    teamName: "홍팀",
                    teamColor: Color("red_05"),
                    teamBG: Color("red_01"),
                    avatarBG: Color("red_03"),
                    slots: lobbyVM.lobbyState.slots.filter({$0.team == .red}),
                    myID: myID,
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
                
                LobbyTeamArea(
                    
                    teamName: "청팀",
                    teamColor: Color("blue_05"),
                    teamBG: Color("blue_01"),
                    avatarBG: Color("blue_03"),
                    slots: lobbyVM.lobbyState.slots.filter({$0.team == .blue}),
                    myID: myID,
                    cardWidth: 340,
                    cardHeight: 236,
                    avatarSize: 115,
                    nameSize: 16,
                    nicknameColor: Color("blue_05")
                )
            }
            //isNicknameInputPresented true면 배경 딤 + 닉네임뷰 표시
            if lobbyVM.isNicknameInputPresented {
                Color.black
                    .opacity(0.45)
                    .ignoresSafeArea()
                
                VStack {
                    Spacer()
                        .frame(height: 92)
                    
                    LobbyNicknameView(lobbyVM: lobbyVM)
                    
                    Spacer()
                        .frame(height: 92)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            if lobbyVM.isSpectatorEntryModalPresented {
                Color.black
                    .opacity(0.45)
                    .ignoresSafeArea()
                
                SpectatorEntryModalView(
                    onEnterAsSpectator: { lobbyVM.isSpectatorEntryModalPresented = false }
                )
                
            }
            if isInviteGuidePresented {
                Color.black
                    .opacity(0.45)
                    .ignoresSafeArea()
                
                InviteGuideModalView {
                    isInviteGuidePresented = false
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
            }
        }
        .navigationBarBackButtonHidden(true)
        .navigationBarHidden(true)
        .navigationDestination(isPresented: $lobbyVM.isGameStarted) {
            IntroView(
                isHostDeprecated: lobbyVM.isHost,
                onExitToLobby: {
                    lobbyVM.isGameStarted = false
                    lobbyVM.lobbyState = SharePlayManager.shared.lobbyState
                    
                },
                onExitToMain: {
                    lobbyVM.isGameStarted = false
                    lobbyVM.isSessionActive = false
                    lobbyVM.lobbyState = .initial
                }
            )
        }
        .onAppear {
            OrientationManager.supportedOrientations = .landscapeRight
            
            SoundManager.instance.playSound (
                name: "LobbyBGM",
                ext: "mp3",
                loop: true
            )
            
            if #available(iOS 16.0, *) {
                if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
                    let geometryUpdate = UIWindowScene.GeometryPreferences.iOS(interfaceOrientations: .landscapeRight)
                    windowScene.requestGeometryUpdate(geometryUpdate)
                }
            }
            
            else { UIDevice.current.setValue(UIInterfaceOrientation.landscapeRight.rawValue, forKey: "orientation")
            }
            lobbyVM.handleLobbyEntry()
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
            
            CircleIconButton(
                systemName: soundManager.isMuted
                ? "speaker.slash.fill"
                : "speaker.wave.2.fill"
            ) {
                soundManager.toggleMute()
            }
        }
        .padding(.horizontal, 60)//48, 56 중에 고민 이 나으려나
        .padding(.top)
    }
    
    var bottomBar: some View{
        HStack(spacing: 60) {
            //관전인원
            //버튼 액션 -> 게임 시작으로 연결해 두었음. 수정 필요.
            HStack{
                Button(action: { lobbyVM.sendGameStart() }) {
                    HStack(spacing: 8) {
                        Image(systemName: "person.3.fill")
                        //play.circle, play.circle.fill, play.fill
                        
                        Text("+\(lobbyVM.lobbyState.spectators.count)")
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
            //초대하기 버튼 액션 -> 게임 시작으로 연결해 두었음. 수정 필요.
            HStack(spacing: 10){
                Button(action: {
                    isInviteGuidePresented = true
                }) {
                    HStack(spacing: 8) {
                        Image(systemName: "plus.circle.fill")
                        Text("초대 방법")
                    }
                    .font(.custom("TmoneyRoundWind-ExtraBold", size: 16))
                    .foregroundColor(Color.orange08)
                    .frame(width: 125, height: 48)
                    .background(Color(hex: "F9D68F"))
                    .cornerRadius(16)
                }
                
                Button(action: { lobbyVM.sendGameStart() }) {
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

struct SlotView: View{
    let myID: UUID?
    let slot: LobbySlot
    let avatarBG: Color
    let avatarSize: CGFloat
    let nameSize: CGFloat
    let nicknameColor: Color
    enum LobbySlotDisplayState {
        case mine
        case occupied
        case empty
    }
    
    func checkDisplaySlotState(for slot: LobbySlot) -> LobbySlotDisplayState {
        
        guard let player = slot.player else {return .empty}
        
        return player.id == myID ? .mine : .occupied
        
    }
    
    var displayState: LobbySlotDisplayState {
        checkDisplaySlotState(for: slot)
    }
    var profileImage: some View {
        LottieView(
            animationName: slot.team == .red
            ? "red-team"
            : "Wink_blue"
        )
        .frame(width: avatarSize, height: avatarSize)
        .clipShape(Circle())
    }
    struct MeBadge: View {
        let color: Color
        
        var body: some View {
            Image(systemName: "flag.checkered")
                .symbolRenderingMode(.monochrome)
            //                .font(.system(size: 15, weight: .black))
                .fontWeight(.medium)
                .foregroundStyle(color)
                .frame(width: 24, height: 24)
                .background(Color.white)
                .clipShape(Circle())
                .overlay {
                    Circle()
                        .stroke(color, lineWidth: 2)
                }
        }
    }
    
    var body: some View{
        
        VStack(spacing: 10){
            ZStack{
                Circle()
                    .fill(avatarBG)
                    .frame(width: avatarSize, height: avatarSize)
                    .overlay {
                        if displayState == .mine {
                            profileImage
                            Circle()
                                .strokeBorder(nicknameColor, lineWidth: 2)
                        }
                        else if displayState == .occupied {
                            profileImage
                        }
                        else if displayState == .empty {
                            
                            Image(
                                slot.team == .red
                                ? "red-team-wait"
                                : "blue-team-wait"
                            )
                            .resizable()
                            .scaledToFit()
                            .frame(width: avatarSize, height: avatarSize)
                            .opacity(0.5)

                        }
                    }
                    .overlay(alignment: .topTrailing) {
                        if displayState == .mine {
                            MeBadge(color: nicknameColor)
                                .offset(x: -4, y: 4)
                        }
                    }
                
            }
            Text(slot.player?.nickname ?? "대기중")
                .font(.custom("TmoneyRoundWind-ExtraBold", size: 12))
                .foregroundColor(nicknameColor)
        }
//        .opacity(displayState == .empty ? 0.35 : 1)
        
    }
}

struct LobbyTeamArea: View {
    let teamName: String
    let teamColor: Color
    let teamBG: Color
    let avatarBG: Color
    let slots: [LobbySlot]
    let myID: UUID?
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
                ForEach(slots){ slot in
                    SlotView(
                        myID: myID,
                        slot: slot,
                        avatarBG: avatarBG,
                        avatarSize: avatarSize,
                        nameSize: nameSize,
                        nicknameColor: nicknameColor,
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
