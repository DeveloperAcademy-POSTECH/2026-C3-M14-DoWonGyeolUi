//
//  LobbyNickname.swift
//  GatherUp
//
//  Created by Erin Yaebin Kim on 6/5/26.
//

import SwiftUI

struct LobbyNicknameView: View {
    @ObservedObject var lobbyVM: LobbyViewModel
    @StateObject private var nicknameVM = LobbyNicknameViewModel()
    @State var name: String = ""
    
    //    init(lobbyVM:LobbyViewModel){
    //        self.lobbyVM = lobbyVM
    //        //self._name = State(initialValue: lobbyVM.makeRandomNickname())
    //    }
    
    var body: some View {
        VStack(spacing: 24){
            VStack(spacing: 10){
                Text("닉네임을 설정하라!")
                    .font(.custom("TmoneyRoundWind-ExtraBold", size: 24))
                    .foregroundColor(Color("sand_08"))
                    .kerning(-2.0)
                
                TextField("닉네임을 설정해주세요", text: $name)
                    .font(.custom("TmoneyRoundWind-ExtraBold", size: 16))
                    .foregroundColor(Color("sand_08"))
                    .padding(.horizontal, 16)
                    .frame(width: 300, height: 48)
                    .background(Color.white) //색상바꾸기
                    .overlay(
                        RoundedRectangle(cornerRadius: 6)
                            .stroke(Color.gray.opacity(0.35), lineWidth: 2)
                    )
                    .clipShape(
                        RoundedRectangle(cornerRadius: 6)
                    )
            }
            
            Button(action: {
                lobbyVM.sendGameStart()
                //lobbyVM.confirmNickname(name)
            }) {
                Text("설정 완료")
                    .font(.custom("TmoneyRoundWind-ExtraBold", size: 16))
                    .foregroundColor(Color.sand01)
                    .frame(width: 125, height: 48)
                    .background(Color.orange05)
                    .cornerRadius(8)
            }
            
        }
        .frame(width: 378, height: 218)
        .background(Color(hex: "F5F5F5"))
        .clipShape(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
        )
        .onAppear(){
            if name.isEmpty{
                name = $lobbyVM.makeRandomNickname
            }
        }
    }
}


#Preview(traits: .landscapeRight){
    LobbyNicknameView(lobbyVM: LobbyViewModel())
}
