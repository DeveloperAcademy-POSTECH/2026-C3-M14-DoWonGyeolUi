import SwiftUI
internal import Combine

// 스코어보드 화면의 데이터 및 애니메이션 연출 상태를 관리하는 뷰 모델
class ScoreViewModel: ObservableObject {
    // 점수 룰렛판의 회전 여부를 제어하는 상태 변수
    @Published var isSpinning: Bool = true
    // 점수 공개 후 승패 연출 및 하단 컨트롤 버튼들의 표시 여부를 제어하는 상태 변수
    @Published var isRevealed: Bool = false
    
    // 홍팀의 최종 점수 저장 변수
    @Published var redScore: Int = 0
    // 청팀의 최종 점수 저장 변수
    @Published var blueScore: Int = 0
    
    // 팀별 최종 점수를 전달받아 저장하고 룰렛 애니메이션 시퀀스를 시작하는 초기화 메서드
    init(red: Int, blue: Int) {
        self.redScore = red
        self.blueScore = blue
        startRoulette()
    }
    
    // 점수 룰렛 회전 및 시간차 승패 공개 연출을 제어하는 메서드
    func startRoulette() {
        // 애니메이션 시작 상태 초기화
        isSpinning = true
        isRevealed = false
        
        // 화면 진입 5초 후 룰렛 회전을 정지하며 감속 스프링 애니메이션 적용
        DispatchQueue.main.asyncAfter(deadline: .now() + 5.0) {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                self.isSpinning = false
            }
            
            // 룰렛이 멈추고 0.5초 후에 승리 팀 영역이 확장되는 슬라이드 애니메이션 수행 (0.4초간 지속)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                withAnimation(.easeInOut(duration: 0.4)) {
                    self.isRevealed = true
                }
            }
        }
    }
}
