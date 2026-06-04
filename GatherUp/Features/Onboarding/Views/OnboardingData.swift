//
//  OnboardingData.swift
//  GatherUp
//
//  Created by Junbeom Kim on 5/29/26.
//

import SwiftUI

// 각 페이지의 중앙에 들어갈 독특한 컴포넌트 형태를 정의합니다.
enum OnboardingContentType {
    case sharePlayIcon   // 1페이지: SharePlay 원형 아이콘 + 손가락
    case centerImage(named: String, handOffset: CGSize) // 2페이지: 커스텀 이미지 + 손가락 위치
    case onlyText        // 3페이지: 이미지 없이 텍스트 중심
}

// 온보딩 한 페이지에 들어갈 데이터 규격입니다.
struct OnboardingPageData: Identifiable {
    let id = UUID()
    let title: String
    let contentType: OnboardingContentType
    let descriptionTop: String
    let descriptionHighlight: String
    let descriptionBottom: String
}

// 📍 실제 온보딩 페이지 리스트 데이터 배열
struct OnboardingData {
    static let pages: [OnboardingPageData] = [
        // ➡️ [1페이지 데이터]
        OnboardingPageData(
            title: "SharePlay\n시작하기",
            contentType: .sharePlayIcon,
            descriptionTop: "메인 페이지 하단에서",
            descriptionHighlight: "[SharePlay]",
            descriptionBottom: " 버튼을 눌러주세요."
        ),
        
        // ➡️ [2페이지 데이터]
        OnboardingPageData(
            title: "함께할 친구\n초대하기",
            contentType: .centerImage(named: "onboarding_friend", handOffset: CGSize(width: 69, height: 105)),
            descriptionTop: "함께할 친구를 모두 선택 후",
            descriptionHighlight: "[Facetime]",
            descriptionBottom: " 버튼을 눌러주세요."
        ),
        
        // ➡️ [3페이지 데이터]
        OnboardingPageData(
            title: "게임 접속하기",
            contentType: .onlyText,
            descriptionTop: "전화를 연결 후\nFaecTime 화면에 팝업이 뜨면",
            descriptionHighlight: "[시작]",
            descriptionBottom: " 버튼을 눌러 접속해주세요."
        )
    ]
}
