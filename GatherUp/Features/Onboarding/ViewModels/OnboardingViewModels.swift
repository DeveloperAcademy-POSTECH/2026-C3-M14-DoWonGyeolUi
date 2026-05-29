//
//  Untitled.swift
//  GatherUp
//
//  Created by Junbeom Kim on 5/29/26.
//

import Foundation
internal import Combine


final class OnboardingViewModel: ObservableObject {
    //final을 붙이면 다른 클래스가 상속해서 사용하지 못 한다. 변형해서 물려받지 않고 여기서만 쓸 클래스. 성능상 이점이 있다고 한다.
    // @Observable과 ObservableObject의 차이. - @Published 필요. 옛날 방식. / import Observation, @Observable 사용하면 더 편한데, 전자를 사용하는 게 프로퍼티 간 차이를 학습하는데 더 좋다고 한다.
    
    @Published var currentPage: Int = 0
    //currentPage는 OnboardingViewModels에서 관리하고, 온보딩 표시하는 bool값은 ContentView에서 관리
    
    var buttonTitle: String {
        currentPage < 2 ? "다음" : "시작하기"
    }
    
    func buttonTapped() -> Bool {
        if currentPage == 2 {
            return true
        }
        else {
            currentPage += 1
            return false
        }
    }
    //버튼을 탭했을 때 온보딩페이지 index가 2보다 작으면 +=1하고 false(온보딩이 끝나지 않았음)를 반환. index가 2일 시(마지막 페이지)true를 반환. 나중에 true면 showOnboarding false로 만들어야 되는데...
 
    }
  



