//
//  OnboardingView.swift
//  GatherUp
//
//  Created by Junbeom Kim on 5/29/26.
//  Created by Sungryong Ryu on 6/04/26.
//

import SwiftUI

struct OnboardingView: View {
    @StateObject var onboardingVM = OnboardingViewModel()
    let onboardingComplete: () -> Void
    
    var body: some View {
        // 모든 요소를 최상단(0,0) 기준으로 아래로 순서대로 쌓아 내립니다.
        ZStack(alignment: .top) {
            
            // opacity 설정해서 비치게 만들기
            Color.black.opacity(0.4)
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                
                // 최상단에서 카드 시작점까지의 거리
                Color.clear
                    .frame(height: 169)
                
                TabView(selection: $onboardingVM.currentPage) {
                    ForEach(0..<OnboardingData.pages.count, id: \.self) { index in
                        OnboardingCardRow(page: OnboardingData.pages[index])
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .frame(height: 498)
                
                // 인디케이터
                DotIndicator(currentPage: onboardingVM.currentPage, totalPageCount: OnboardingData.pages.count)
                    .padding(.top, 15)
                
                // 인디케이터와 다음 버튼 사이 간격
                Spacer()
                    .frame(height: 70)
                
                // 다음 버튼
                OnboardingNextButton(title: onboardingVM.buttonTitle) {
                    withAnimation(.easeInOut) {
                        let isCompleted = onboardingVM.buttonTapped()
                        if isCompleted {
                            onboardingComplete()
                        }
                    }
                }
                .padding(.horizontal, 24)
                
                // 최하단 남은 절대 여백 (56px) 자동 유지용 Spacer
                Spacer()
            }
            .ignoresSafeArea(.all)
        }
    }
}

// 온보딩 카드 뷰 (재사용 가능)
struct OnboardingCardRow: View {
    let page: OnboardingPageData
    
    var body: some View {
        VStack(spacing: 0) {
            switch page.contentType {
            case .sharePlayIcon, .centerImage:
                
                // 공통 대제목
                Text(page.title)
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(Color("gray_11"))
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .padding(.top, 46)
                    .fixedSize(horizontal: false, vertical: true)
                
                Spacer(minLength: 10)
                
                // 중앙 콘텐츠 구역
                if case .sharePlayIcon = page.contentType {
                    ZStack {
                        Circle()
                            .fill(Color(hex: "FFEDDE"))
                            .frame(width: 239, height: 239)
                        
                        Circle()
                            .fill(Color("orange_01"))
                            .frame(width: 141, height: 141)
                        
                        HStack(spacing: 6) {
                            Image(systemName: "shareplay")
                                .font(.system(size: 22, weight: .regular))
                            Text("SharePlay")
                                .font(.system(size: 20, weight: .regular))
                        }
                        .foregroundColor(Color("gray_01"))
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(RoundedRectangle(cornerRadius: 10.11).fill(Color(hex: "1C231E")))
                        .overlay(
                            Image(systemName: "hand.tap.fill")
                                .font(.system(size: 32))
                                .foregroundColor(Color("orange_04"))
                                .offset(x: 72, y: 25)
                        )
                    }
                } else if case .centerImage(let imageName, let handOffset) = page.contentType {
                    Image(imageName)
                        .resizable()
                        .scaledToFit()
                        .frame(height: 239)
                        .overlay(
                            Image(systemName: "hand.tap.fill")
                                .font(.system(size: 32))
                                .foregroundColor(Color("orange_04"))
                                .offset(x: handOffset.width, y: handOffset.height)
                        )
                }
                
                Spacer(minLength: 10)
                
                // 공통 하단 설명 문구
                VStack(spacing: 4) {
                    Text(page.descriptionTop)
                        .font(.system(size: 18, weight: .regular))
                        .foregroundColor(Color(hex:"282828"))
                    
                    HStack(spacing: 0) {
                        Text(page.descriptionHighlight)
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(Color("orange_05"))
                        Text(page.descriptionBottom)
                            .font(.system(size: 18, weight: .regular))
                            .foregroundColor(Color(hex:"282828"))
                    }
                }
                .multilineTextAlignment(.center)
                .padding(.bottom, 61)
                
            case .onlyText:
                // 1. 대제목
                Text(page.title)
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(Color("gray_11"))
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .padding(.top, 46)
                    .fixedSize(horizontal: false, vertical: true)
                
                Spacer(minLength: 10)
                
                // 2. 설명 상단 문구
                VStack(spacing: 4) {
                    Text("전화를 연결 후")
                        .font(.system(size: 18, weight: .regular))
                        .foregroundColor(Color(hex:"282828"))
                    
                    Text("FaceTime 화면에 팝업이 뜨면")
                        .font(.system(size: 18, weight: .regular))
                        .foregroundColor(Color(hex:"282828"))
                    
                    HStack(spacing: 0) {
                        Text(page.descriptionHighlight)
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(Color("orange_05"))
                        Text(page.descriptionBottom)
                            .font(.system(size: 18, weight: .regular))
                            .foregroundColor(Color(hex:"282828"))
                    }
                }
                .multilineTextAlignment(.center)
                
                Spacer(minLength: 10)
                
                // 3. 중앙 이미지
                Image("onboarding_start")
                    .resizable()
                    .scaledToFit()
                    .padding(.horizontal, 40.5)
                
                Spacer(minLength: 10)
                
                
                // 4. 설명 하단 문구
                VStack(spacing: 4) {
                    HStack(spacing: 0) {
                        Text("[시작]")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(Color("orange_05"))
                        Text(" 버튼을 누르면")
                            .font(.system(size: 18, weight: .regular))
                            .foregroundColor(Color(hex:"282828"))
                    }
                    
                    Text("대기실로 바로 입장합니다\n\n이제 게임을 함께 즐겨보세요!")
                        .font(.system(size: 18, weight: .regular))
                        .foregroundColor(Color(hex:"282828"))
                }
                .multilineTextAlignment(.center)
                .padding(.bottom, 62)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 498) // 카드 크기 고정
        .background(RoundedRectangle(cornerRadius: 24).fill(.white))
        .padding(.horizontal, 24)
    }
}

// 다음 버튼 컴포넌트
struct OnboardingNextButton: View {
    let title: String
    let action: () -> Void
    
    // 버튼 텍스트가 "시작하기"일 때는 orange_05, 그 외(다음 등)에는 orange_04를 반환합니다.
    private var buttonBackgroundColor: Color {
        title == "시작하기" ? Color("orange_05") : Color("orange_04")
    }
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(Color("gray_01"))
                .frame(maxWidth: .infinity)
                .frame(height: 60)
                .background(RoundedRectangle(cornerRadius: 8).fill(buttonBackgroundColor)) // 💡 동적 색상 적용
        }
    }
}

// 점 인디케이터 컴포넌트
struct DotIndicator: View {
    let currentPage: Int
    let totalPageCount: Int
    
    var body: some View {
        HStack(spacing: 8) {
            ForEach(0..<totalPageCount, id: \.self) { index in
                Circle()
                    .fill(index == currentPage ? Color("orange_05") : Color("gray_03"))
                    .frame(width: 8, height: 8)
            }
        }
    }
}

#Preview("통합 온보딩 메인 화면") {
    OnboardingView(onboardingComplete: {
        print("온보딩 완료!")
    })
}
