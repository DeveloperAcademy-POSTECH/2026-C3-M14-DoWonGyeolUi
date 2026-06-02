//
//  MainView.swift
//  GatherUp
//
//  Created by 채유성 on 5/30/26.
//
// TODO: 추후 UI 변경해야함

import SwiftUI
import GroupActivities

struct MainView: View {
    @StateObject private var lobbyVM = LobbyViewModel()
    @State private var showSheet = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                Image("MainPageBG")
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
                
                
                
                VStack() {
                    
                    Image("MainLogo")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 304, height: 218)
                    
                    Spacer().frame(height: 36)
                    
                    Image("MainCharacter")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 209.35, height: 356)
                    
                    Spacer().frame(height: 24)
                    
                    Button {
                        // SharePlay 시스템 세션 활성화 + 참여자 초대 UI 호출
                        // Models 파일로 이동
                        Task {
                            do {
                                _ = try await GatherUpActivity().activate()
                                showSheet = true
                            } catch {
                                print("SharePlay activation failed:", error)
                            }
                        }
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: "shareplay")
                            Text("SharePlay")
                        }
                        .font(.title3)
                        .frame(width: 199, height: 57)
                        .foregroundColor(.white)
                        //                        .padding(.vertical, 14)
                        //                        .padding(.horizontal, 24)
                        .background(Color.black) // 디자인 시스템으로 변경
                        .cornerRadius(12)
                    }
                }
                .padding()
            }
            
            // LobbyView로 라우팅 (SharePlay 연결 완료 시)
            .navigationDestination(isPresented: $lobbyVM.isSessionActive) {
                LobbyView(lobbyVM: lobbyVM)
            }
            
            // SharePlay 참여자 초대 UI
            .sheet(isPresented: $showSheet) {
                ActivitySharingViewController(activity: GatherUpActivity())
            }
            
            .onChange(of: lobbyVM.isSessionActive) { _, isActive in
                if isActive {
                    showSheet = false
                }
            }
        }
    }
}

#Preview {
    MainView()
}
