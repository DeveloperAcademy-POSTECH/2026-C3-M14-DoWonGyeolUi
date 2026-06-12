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
    @State private var isProcessing = false
    let onboardingComplete: () -> Void
    
    var body: some View {
        ZStack(alignment: .top) {
            
            Color.black.opacity(0.4)
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                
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
                
                DotIndicator(currentPage: onboardingVM.currentPage, totalPageCount: OnboardingData.pages.count)
                    .padding(.top, 15)
                
                Spacer()
                    .frame(height: 70)
                
                OnboardingNextButton(title: onboardingVM.buttonTitle) {
                    guard !isProcessing else { return }
                    isProcessing = true
                    withAnimation(.easeInOut(duration: 0.25)) {
                        let isCompleted = onboardingVM.buttonTapped()
                        if isCompleted {
                            onboardingVM.reset() 
                            onboardingComplete()
                        }
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                        isProcessing = false
                    }
                }
                .padding(.horizontal, 24)
                
                Spacer()
            }
            .ignoresSafeArea(.all)
        }
        .onAppear {
            print("Onboarding appeared")
            onboardingVM.reset()
        }
    }
}

// 온보딩 카드 뷰 (재사용 가능)
struct OnboardingCardRow: View {
    let page: OnboardingPageData
    var headTitle: some View {
        Text(page.title)
            .font(.custom("TmoneyRoundWind-ExtraBold", size: 24))
            .foregroundColor(Color("gray_11"))
            .multilineTextAlignment(.center)
            .lineSpacing(4)
            .padding(.top, 46)
            .fixedSize(horizontal: false, vertical: true)
        
    }
    var sharePlayCircle: some View {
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
    }
    var onboardingFriendImage: some View {
        Image("onboarding_friend")
            .resizable()
            .scaledToFit()
            .frame(height: 239)
            .overlay(
                Image(systemName: "hand.tap.fill")
                    .font(.system(size: 32))
                    .foregroundColor(Color("orange_04"))
                    .offset(x:69, y:105 )
            )
    }
    var onboardingStartImage: some View {
        Image("onboarding_start")
            .resizable()
            .scaledToFit()
            .padding(.horizontal, 40.5)
    }
    func bodyText(_ text: String) -> some View {
        Text(text)
            .font(.custom("TmoneyRoundWind-Regular", size: 18))
            .foregroundColor(Color(hex:"282828"))
    }
    func highliteText(_ text: String) -> some View {
        Text(text)
            .font(.custom("TmoneyRoundWind-ExtraBold", size: 16))
            .foregroundColor(Color("orange_05"))
    }
    func highliteTextAndbodyText(_ highligt: String, _ body: String) -> some View {
        HStack(spacing: 0) {
            highliteText(highligt)
            bodyText(body)
        }
    }
    
    var body: some View {
        VStack(spacing: 0) {
            switch page.contentType {
            case .sharePlayIcon, .centerImage:
                
                // 1. 공통 대제목
                headTitle
                Spacer(minLength: 10)
                
                // 중앙 콘텐츠 구역
                if case .sharePlayIcon = page.contentType {
                    sharePlayCircle
                    
                } else if case .centerImage = page.contentType {
                    onboardingFriendImage
                }
                
                Spacer(minLength: 10)
                
                // 공통 하단 설명 문구
                VStack(spacing: 4) {
                    bodyText(page.descriptionTop)
                    
                    HStack(spacing: 0) {
                        highliteText(page.highlightText)
                        bodyText(page.descriptionBottom)
                    }
                }
                .multilineTextAlignment(.center)
                .padding(.bottom, 61)
                
            case .onlyText:
                // 1. 대제목
                headTitle
                Spacer(minLength: 10)
                
                // 2. 설명 상단 문구
                VStack(spacing: 4) {
                    bodyText(page.descriptionTop)
                    highliteTextAndbodyText(page.highlightText, page.descriptionBottom)
                }
                .multilineTextAlignment(.center)
                
                Spacer(minLength: 10)
                
                // 3. 중앙 이미지
                
                onboardingStartImage
                Spacer(minLength: 10)
                    .overlay(
                        Image(systemName: "hand.tap.fill")
                            .font(.system(size: 32))
                            .foregroundColor(Color("orange_04"))
                            .offset(x:125, y: -25 )
                    )
                
                
                // 4. 설명 하단 문구
                VStack(spacing: 4) {
                    highliteTextAndbodyText(page.highlightText, "버튼을 누르면")
                    bodyText("대기실로 입장합니다.")
                        .padding(.bottom, 20)
                    bodyText("이제 게임을 함께 즐겨보세요!")
                }
                .multilineTextAlignment(.center)
                .padding(.bottom, 62)
            }
        }
        .modifier(OnboardingCardStyle())
    }
}

struct OnboardingCardStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .frame(maxWidth: .infinity)
            .frame(height: 498) // 카드 크기 고정
            .background(RoundedRectangle(cornerRadius: 24).fill(.white))
            .padding(.horizontal, 24)
    }
    
}
// 터치 시 투명도 없이 어두워지기만 하는 버튼
struct OnboardingButtonStyle: ButtonStyle {
    let backgroundColor: Color
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(backgroundColor)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.black.opacity(configuration.isPressed ? 0.15 : 0))
            )
    }
}

// 다음 버튼 컴포넌트
struct OnboardingNextButton: View {
    let title: String
    let action: () -> Void
    
    // 버튼 텍스트가 "시작하기"일 때는 orange_05, 그 외(다음 등)에는 orange_04를 반환합니다.
    private var buttonBackgroundColor: Color {
        title == "시작하기" ? Color("orange_04") : Color("orange_03")
    }
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.custom("TmoneyRoundWind-ExtraBold", size: 16))
                .foregroundStyle(Color("gray_01"))
                .frame(maxWidth: .infinity)
                .frame(height: 60)
        }
        // 기본 DefaultButtonStyle 대신 배경이 비치지 않는 커스텀 스타일을 지정합니다.
        .buttonStyle(OnboardingButtonStyle(backgroundColor: buttonBackgroundColor))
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
