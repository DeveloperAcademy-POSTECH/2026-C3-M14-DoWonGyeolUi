//
//  OnboardingViewModel.swift
//  GatherUp
//
//  Created by Junbeom Kim on 5/29/26.
//

import Foundation
import Combine


final class OnboardingViewModel: ObservableObject {
    //final을 붙이면 다른 클래스가 상속해서 사용하지 못 함. 변형해서 물려받지 않고 사용할 클래스. 성능상 이점이 있음.
    // ObservableObject은 @Published와 함께 사용. ios 16 이하 버전에도 사용 가능. import Combine 필요.
    // @Observable 별도 Property wrapper 없이 내부 변수를 Observable하게 만들어줌. import Observation 필요.
    
    @Published var currentPage: Int = 0
    //currentPage는 OnboardingViewModels에서 관리. 온보딩 표시하는 bool값은 ContentView에서 관리.
    
    private let lastPageIndex: Int = 2 //온보딩 마지막 페이지 인덱스.
    
    var buttonTitle: String {
        currentPage < lastPageIndex ? "다음" : "시작하기"
    }
    
    func buttonTapped() -> Bool {
        print("currentPage:", currentPage)
        
        if currentPage == lastPageIndex {
            return true
        }
        else {
            currentPage += 1
            return false
        }
    }
    
    func reset() {
        currentPage = 0
    }
}



