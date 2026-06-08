//
//  ConfettieView.swift
//  GatherUp
//
//  Created by 채유성 on 6/8/26.
//

import SwiftUI

// 2차 함수 기반 포물선 궤적 계산 (완벽한 포물선 구현)
struct ParabolaModifier: AnimatableModifier {
    var progress: Double
    let startX: CGFloat
    let targetX: CGFloat
    let startY: CGFloat
    let peakY: CGFloat
    let endY: CGFloat
    
    var animatableData: Double {
        get { progress }
        set { progress = newValue }
    }
    
    func body(content: Content) -> some View {
        let t = CGFloat(progress)
        let x = startX + (targetX - startX) * t
        // 포물선 방정식: y = startY + (peakY - startY) * (4 * t * (1 - t)) + (endY - startY) * t
        let y = startY + (peakY - startY) * (4 * t * (1 - t)) + (endY - startY) * t
        
        return content.position(x: x, y: y)
    }
}

struct ConfettiPieceView: View {
    let color: Color
    let size: CGFloat
    let isRedSide: Bool // Bool로만 팀 구분
    let screenWidth: CGFloat
    let screenHeight: CGFloat
    
    @State private var progress: Double = 0
    @State private var rotation: Double = 0
    @State private var wobble: CGFloat = 0
    @State private var opacity: Double = 1.0
    
    var body: some View {
        let startX: CGFloat = isRedSide ? -50 : screenWidth + 50
        let targetX = isRedSide ? CGFloat.random(in: screenWidth * 0.1...screenWidth * 0.5) : CGFloat.random(in: screenWidth * 0.5...screenWidth * 0.9)
        let startY: CGFloat = screenHeight + 20
        
        // 괄호를 사용하여 범위 연산자 오해 제거
        let peakY: CGFloat = CGFloat.random(in: -50.0...(20))
        let endY: CGFloat = screenHeight + 50
        
        Rectangle()
            .fill(color)
            .frame(width: size, height: size * 0.6)
            .rotationEffect(.degrees(rotation))
            .offset(x: wobble)
            .modifier(ParabolaModifier(progress: progress, startX: startX, targetX: targetX, startY: startY, peakY: peakY, endY: endY))
            .opacity(opacity)
            .onAppear {
                let duration = Double.random(in: 2.5...3.5)
                
                // 포물선 궤적 실행
                withAnimation(.linear(duration: duration)) { progress = 1.0 }
                
                // 좌우 나풀거림
                withAnimation(.easeInOut(duration: 0.5).repeatForever(autoreverses: true)) {
                    wobble = CGFloat.random(in: -30...30)
                }
                
                // 회전
                withAnimation(.linear(duration: duration)) {
                    rotation = Double.random(in: 360...720)
                }
                
                // 서서히 사라짐
                DispatchQueue.main.asyncAfter(deadline: .now() + duration * 0.8) {
                    withAnimation(.easeOut(duration: duration * 0.2)) { opacity = 0 }
                }
            }
    }
}

struct ConfettiView: View {
    var isRedWinning: Bool? // true: 홍팀 승리, false: 청팀 승리, nil: 무승부
    private let colors: [Color] = [.red, .blue, .yellow, .green, .pink, .purple, .orange, .cyan]
    
    var body: some View {
        GeometryReader { geo in
            ZStack {
                if let isRed = isRedWinning {
                    ForEach(0..<80, id: \.self) { index in
                        ConfettiPieceView(
                            color: colors[index % colors.count],
                            size: CGFloat.random(in: 12...18),
                            isRedSide: isRed,
                            screenWidth: geo.size.width,
                            screenHeight: geo.size.height
                        )
                    }
                }
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false) // 파티클이 버튼 클릭을 방해하지 않게 함
    }
}
