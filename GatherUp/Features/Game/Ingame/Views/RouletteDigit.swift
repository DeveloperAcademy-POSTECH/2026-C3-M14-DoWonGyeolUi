import SwiftUI

// 스코어보드에서 개별 숫자 한 칸의 룰렛 회전 애니메이션을 담당하는 뷰
struct RouletteDigit: View {
    // 룰렛이 최종적으로 멈춰야 하는 목표 숫자
    let targetDigit: Int
    // 현재 룰렛의 회전 상태 제어용 바인딩 변수
    @Binding var isSpinning: Bool
    
    // 룰렛 애니메이션의 현재 세로축 위치 인덱스 추적 변수
    @State private var offsetIndex: CGFloat = 0
    // 회전 효과 연출용 무작위 숫자 리스트 및 최종 목표 숫자를 포함하는 배열
    let digits: [Int]
    
    // 목표 숫자 수신 및 초기 임의 숫자 배열 생성을 위한 초기화 메서드
    init(targetDigit: Int, isSpinning: Binding<Bool>) {
        self.targetDigit = targetDigit
        self._isSpinning = isSpinning
        
        // 50개의 무작위 숫자를 생성한 후 배열의 맨 마지막에 실제 목표 점수 삽입
        var randoms = (0..<50).map { _ in Int.random(in: 0...9) }
        randoms.append(targetDigit)
        self.digits = randoms
    }
    
    var body: some View {
        // 상위 컨테이너의 크기를 측정하여 동적 레이아웃을 구성하는 프레임워크
        GeometryReader { geo in
            // 세로축으로 배열 내부의 숫자들을 공백 없이 일렬 배치
            VStack(spacing: 0) {
                ForEach(0..<digits.count, id: \.self) { index in
                    Text("\(digits[index])")
                        .font(.system(size: 60, weight: .black, design: .rounded))
                        .foregroundColor(.black)
                        .frame(width: geo.size.width, height: geo.size.height)
                }
            }
            // 활성화된 숫자 인덱스와 높이 값을 계산하여 세로축 위치 스크롤 이동
            .offset(y: -offsetIndex * geo.size.height)
            // 뷰 렌더링 시점에 감속 애니메이션을 적용하여 최종 목표 점수 위치까지 이동
            .onAppear {
                // 5초 동안 지정된 큐빅 베지에 곡선 경로를 따라 부드럽게 감속하며 하강하는 애니메이션 효과
                withAnimation(.timingCurve(0.1, 0.85, 0.2, 1.0, duration: 5.0)) {
                    offsetIndex = CGFloat(digits.count - 1)
                }
            }
        }
        .frame(width: 50, height: 80)
        .background(Color.white)
        .cornerRadius(12)
        // 컴포넌트 프레임 경계선을 벗어나는 회전용 무작위 숫자 리스트 레이어 마스킹 처리
        .clipped()
        .shadow(color: .black.opacity(0.3), radius: 4, x: 0, y: 4)
    }
}
