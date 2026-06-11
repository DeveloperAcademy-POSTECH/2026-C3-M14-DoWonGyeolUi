//
//  SpectatorToastView.swift
//  GatherUp
//
//  Created by Erin Yaebin Kim on 6/10/26.
//

import SwiftUI

struct SpectatorToastView: View {
    var body: some View {
        Text("관전 중에는 조작할 수 없어요")
            .font(.custom("TmoneyRoundWind-ExtraBold", size: 16))
            .foregroundColor(.white)
            .padding(.horizontal, 36)
            .padding(.vertical, 10)
            .background(Color.black.opacity(0.25))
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
        SpectatorToastView()
    }
}


//MARK: -IngameView에서 토스트 추가
//사용해도 되고, 사용하지 않아도 됩니다!! 아롬의 마음대로...
//if viewModel.isSpectatorToastPresented {
//                VStack {
//                    Spacer()
//
//                    SpectatorToastView()
//                        .padding(.bottom, 36)  //이거는 상황봐서 빼도 될 것 같아요 
//                }
//                .frame(maxWidth: .infinity, maxHeight: .infinity)
//                .transition(.opacity)
//                .zIndex(10)
//            }
//        }
//        .animation(.easeInOut(duration: 0.2), value: viewModel.isSpectatorToastPresented)
//MARK: -ViewModel에
//@Published var isSpectatorToastPresented = false
//
//private var toastTask: Task<Void, Never>?
//
//var isMeSpectator: Bool {
//    guard let myID = SharePlayManager.shared.currentSession?.localParticipant.id else {
//        return false
//    }
//
//    return SharePlayManager.shared.lobbyState.spectators.contains {
//        $0.id == myID
//    }
//}
//
//func showSpectatorToast() {
//    toastTask?.cancel()
//
//    isSpectatorToastPresented = true
//
//    toastTask = Task {
//        try? await Task.sleep(nanoseconds: 1_500_000_000)
//
//        await MainActor.run {
//            self.isSpectatorToastPresented = false
//        }
//    }
//}
//MARK: - 타일 터치 부분 수정사항
//.onTapGesture {
//    if viewModel.isMeSpectator {
//        viewModel.showSpectatorToast()
//        return
//    }
//
//    viewModel.flipTile(tile)
//}


