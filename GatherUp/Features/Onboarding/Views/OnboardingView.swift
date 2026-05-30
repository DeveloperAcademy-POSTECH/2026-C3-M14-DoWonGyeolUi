//
//  OnboardingView.swift
//  GatherUp
//
//  Created by Junbeom Kim on 5/29/26.
//

import SwiftUI

struct OnboardingView: View {
    @StateObject var onboardingVM = OnboardingViewModel()
    let onboardingComplete: () -> Void
    var body: some View {
        
        VStack {
            VStack {
                TabView(selection: $onboardingVM.currentPage) {
                    FirstOnboardingView()
                        .tag(0)
                    
                    
                    SecondOnboardingView()
                        .tag(1)
                    
                    ThirdOnboardingView()
                        .tag(2)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
            }
            Spacer()
            
            DotIndicator(currentPage: onboardingVM.currentPage)
                .padding(.bottom, 22)
            
            OnboardingNextButton(title: onboardingVM.buttonTitle)  {
                withAnimation(.easeInOut) {
                    
                    let isCompleted = onboardingVM.buttonTapped()
                    
                    if isCompleted {
                        onboardingComplete()
                    }
                }
                
            }
            
        }
        
    }
}

struct OnboardingNextButton: View {
    
    let title: String
    let action: () -> Void
    
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.title3)
                .fontWeight(.bold)
                .foregroundStyle(Color.white)
                .frame(width: 344, height:60)
                .background(RoundedRectangle(cornerRadius: 16).fill(.orange))
        }
    }
}

struct DotIndicator: View {
    let currentPage: Int
    
    var body: some View {
        
        HStack{
            ForEach(0..<3, id: \.self) {
                index in Circle()
                    .fill(index == currentPage ? Color.primary : Color.secondary)
                    .frame(width:8, height:8)
            }
        }
    }
    
}

