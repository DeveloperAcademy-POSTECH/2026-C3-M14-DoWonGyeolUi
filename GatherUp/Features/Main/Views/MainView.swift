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
                
                VStack(spacing: 24) {
                    Text("GatherUp 메인페이지")
                        .font(.largeTitle)
                        .bold()
                    
                    Button {
                        // SharePlay 시스템 세션 활성화 + 참여자 초대 UI 호출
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
                            Text("게임 시작 (참여자 초대)")
                        }
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding(.vertical, 16)
                        .padding(.horizontal, 32)
                        .background(Color.blue)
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
