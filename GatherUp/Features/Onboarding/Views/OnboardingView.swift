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
        // 모든 요소를 물리적 화면 최상단(0,0) 기점으로 쌓아 올립니다.
        ZStack(alignment: .top) {
            
            // 📍 [배경 고정] 드래그해도 움직이지 않는 정적 배경
            Image("onboarding_background")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
            
            // 📦 [통합 탭뷰] 하나의 OnboardingCardRow 뷰를 데이터 개수만큼 돌려서 재사용합니다!
            TabView(selection: $onboardingVM.currentPage) {
                ForEach(0..<OnboardingData.pages.count, id: \.self) { index in
                    OnboardingCardRow(page: OnboardingData.pages[index])
                        .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .ignoresSafeArea(.all) // TabView 자체를 화면 전체 크기로 확장
            
            // 📐 [하단 고정 컴포넌트 레이아웃 기둥]
            VStack(spacing: 0) {
                // 물리적 화면 맨 위(0)에서부터 카드 상단(169) + 카드 높이(498) = 정확히 667pt의 벽을 세웁니다.
                Color.clear
                    .frame(height: 667)
                
                // 📍 부모 뷰 통합 페이지 인디케이터 (카드 바로 밑 간격 정확히 15)
                DotIndicator(currentPage: onboardingVM.currentPage, totalPageCount: OnboardingData.pages.count)
                    .padding(.top, 15)
                    .padding(.bottom, 75) // 다음 버튼과의 간격 정확히 75 고정
                
                // 📦 부모 뷰 통합 다음 버튼
                OnboardingNextButton(title: onboardingVM.buttonTitle) {
                    withAnimation(.easeInOut) {
                        let isCompleted = onboardingVM.buttonTapped()
                        if isCompleted {
                            onboardingComplete()
                        }
                    }
                }
                .padding(.horizontal, 24)
                
                Spacer()
            }
            .ignoresSafeArea(.all) // 하단 기둥 기점도 노치를 무시하고 최상단(0)부터 계산
        }
    }
}

// ⬜️재사용되는 온보딩 카드 뷰
struct OnboardingCardRow: View {
    let page: OnboardingPageData
    
    var body: some View {
        // 💡 [핵심 수정] TabView가 카드를 강제로 화면 중앙으로 끌어내리지 못하도록
        // 뷰의 크기를 화면 전체로 키우고 정렬을 상단(.top)으로 꽉 묶어버립니다.
        VStack(spacing: 0) {
            
            // 이 내부 VStack이 실제 498pt 짜리 '흰색 카드' 역할을 합니다.
            VStack(spacing: 0) {
                switch page.contentType {
                case .sharePlayIcon, .centerImage:
                    // ➡️ [1, 2페이지 표준 레이아웃]: 대제목 -> 이미지 -> 하단 문구
                    // 1. 공통 대제목
                    Text(page.title)
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(Color("gray_11"))
                        .multilineTextAlignment(.center)
                        .lineSpacing(4)
                        .padding(.top, 46)
                        .fixedSize(horizontal: false, vertical: true)
                    
                    Spacer(minLength: 22)
                    
                    // 2. 가변형 중앙 콘텐츠 구역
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
                            .foregroundColor(.white)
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
                            .padding(.top, 10)
                            .overlay(
                                Image(systemName: "hand.tap.fill")
                                    .font(.system(size: 32))
                                    .foregroundColor(Color("orange_04"))
                                    .offset(x: handOffset.width, y: handOffset.height)
                            )
                    }
                    
                    Spacer(minLength: 22)
                    
                    // 3. 공통 하단 안내 설명 문구
                    VStack(spacing: 4) {
                        Text(page.descriptionTop)
                            .font(.system(size: 18, weight: .regular))
                            .foregroundColor(Color(hex:"282828"))
                            .multilineTextAlignment(.center)
                        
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
                    // ➡️ [3페이지 전용 독립 레이아웃]
                    // 1. 대제목
                    Text(page.title)
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(Color("gray_11"))
                        .multilineTextAlignment(.center)
                        .lineSpacing(4)
                        .padding(.top, 46)
                        .fixedSize(horizontal: false, vertical: true)
                    
                    Spacer(minLength: 20)
                    
                    // 2. 설명 상단 문구
                    VStack(spacing: 4) {
                        Text("전화를 연결 후")
                            .font(.system(size: 18, weight: .regular))
                            .foregroundColor(Color(hex:"282828"))
                        
                        HStack(spacing: 0) {
                            Text("FaceTime 화면에 팝업이 뜨면")
                                .font(.system(size: 18, weight: .regular))
                                .foregroundColor(Color(hex:"282828"))
                        }
                        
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
                    
                    Spacer(minLength: 24)
                    
                    // 3. 중앙 이미지 구역
                    Image("onboarding_start")
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: .infinity)
                        .padding(.horizontal, 40.5)
                    
                    Spacer(minLength: 53)
                    
                    // 4. 설명 하단 문구
                    VStack(spacing: 12) {
                        HStack(spacing: 0) {
                            Text("[시작]")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(Color("orange_05"))
                        }
                        Text("대기실로 바로 입장합니다")
                            .font(.system(size: 18, weight: .regular))
                            .foregroundColor(Color(hex:"282828"))
                        
                        Text("이제 게임을 함께 즐겨보세요!")
                            .font(.system(size: 18, weight: .regular))
                            .foregroundColor(Color(hex:"282828"))
                            .padding(.top, 8)
                    }
                    .multilineTextAlignment(.center)
                    .padding(.bottom, 40)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 498) // 카드 높이 498 절대 고정
            .background(RoundedRectangle(cornerRadius: 32).fill(.white)) // 시크한 라운드 값 적용
            .padding(.horizontal, 24)
            // 💡 물리적인 화면 맨 위에서부터 정확히 169pt 밑에 고정
            .padding(.top, 169)
            
            // 💡 [핵심 추가] 카드를 맨 위로 바짝 밀어 올리고 아래 공간을 가득 채워주는 밀개 역할을 합니다.
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top) // TabView 내부에서 전체 크기로 상단 정렬 강제
    }
}

// 📦 다음 버튼 컴포넌트
struct OnboardingNextButton: View {
    let title: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(Color.white)
                .frame(maxWidth: .infinity)
                .frame(height: 60)
                .background(RoundedRectangle(cornerRadius: 16).fill(Color("orange_04")))
        }
    }
}

// 📍 점 인디케이터 컴포넌트
struct DotIndicator: View {
    let currentPage: Int
    let totalPageCount: Int
    
    var body: some View {
        HStack(spacing: 8) {
            ForEach(0..<totalPageCount, id: \.self) { index in
                Circle()
                    .fill(index == currentPage ? Color("orange_05") : Color(white: 0.85))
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
