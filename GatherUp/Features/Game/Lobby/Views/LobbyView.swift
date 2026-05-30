//
//  LobbyView.swift
//  GatherUp
//
//  Created by 채유성 on 5/30/26.
//  게임 - 대기실 View (테스트를 위해 임시로 작성한 코드이므로 코드 내용에 대한 주석은 작성하지 않음)
//  TODO: 추후 진짜 대기실 View로 변경해야함

import SwiftUI

struct LobbyView: View {
    @ObservedObject var lobbyVM: LobbyViewModel
    
    var body: some View {
        GeometryReader { geometry in
            HStack(spacing: 40) {
                VStack(alignment: .leading, spacing: 12) {
                    Text("대기실")
                        .font(.title)
                        .bold()
                    Text("가로 모드 테스트\n버튼을 눌러주세요")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
                
                VStack(spacing: 20) {
                    Text("현재 카운트: \(lobbyVM.count)")
                        .font(.system(size: 32, weight: .bold, design: .monospaced))
                    
                    Button(action: { lobbyVM.incrementCount() }) {
                        Text("버튼")
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding(.vertical, 18)
                            .padding(.horizontal, 36)
                            .background(Color.green)
                            .cornerRadius(15)
                    }
                }
            }
            .padding(30)

            .frame(width: geometry.size.height, height: geometry.size.width)
            .background(Color(.systemBackground))
            .rotationEffect(.degrees(90))
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
        .edgesIgnoringSafeArea(.all)
        .navigationBarBackButtonHidden(true)
    }
}
