//
//  MainView.swift
//  GatherUp
//
//  Created by 채유성 on 5/30/26.
//


import SwiftUI
import GroupActivities

struct MainView: View {
    @StateObject private var lobbyVM = LobbyViewModel()
    @State private var showSheet = false // 🟢 시트 제어 상태 변수 추가

    var body: some View {
        NavigationStack {
            ZStack {
                Color(.systemBackground)
                    .ignoresSafeArea()

                VStack(spacing: 24) {
                    Text("GatherUp 메인")
                        .font(.largeTitle)
                        .bold()

                    Button {
                        // 🟢 시스템 인프라 활성화와 동시에 주소록 피커 시트를 띄웁니다.
                        Task {
                            try? await GatherUpActivity().activate()
                            showSheet = true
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
            .navigationDestination(isPresented: $lobbyVM.isSessionActive) {
                LobbyView(lobbyVM: lobbyVM)
            }
            // 🟢 누락되었던 쉐어플레이 주소록/FaceTime 컨트롤러 래퍼 시트 부착
            .sheet(isPresented: $showSheet) {
                ActivitySharingViewController(activity: GatherUpActivity())
            }
            // 🟢 상대방이 전화를 받아 방이 활성화되면 켜져있던 시트를 자연스럽게 닫아줍니다.
            .onChange(of: lobbyVM.isSessionActive) { isActive in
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
