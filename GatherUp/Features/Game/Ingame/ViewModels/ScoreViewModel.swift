import SwiftUI
internal import Combine

// 스코어보드 화면의 데이터 및 애니메이션 연출 상태를 관리하는 뷰 모델
class ScoreViewModel: ObservableObject {
    
    // 배너가 화면 양옆에서 슬라이드하여 들어왔는지 여부
    @Published var isBannerEntered: Bool = false
    // 점수 룰렛 회전 상태
    @Published var isSpinning: Bool = false
    // 결과(승패) 공개 및 영역 확장 애니메이션 상태
    @Published var isRevealed: Bool = false
    
    // 퇴장 애니메이션이 진행 중임을 나타내는 상태 변수 (버튼 중복 클릭 방지)
    @Published var isDismissing: Bool = false
    
    @Published var redScore: Int = 0
    @Published var blueScore: Int = 0
    
    init(red: Int, blue: Int) {
        self.redScore = red
        self.blueScore = blue
        startSequence()
    }
    
    // 등장 시퀀스 가동
    func startSequence() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                self.isBannerEntered = true
            }
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            self.isSpinning = true
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 4.0) {
            withAnimation(.easeInOut(duration: 0.6)) {
                self.isRevealed = true
            }
        }
    }
    
    // 커진 상태 그대로 즉시 양옆으로 갈라지며 나가는 퇴장 애니메이션 시퀀스
    func dismissSequence(action: @escaping () -> Void) {
        // 이미 퇴장 중이면 중복 실행 방지
        guard !isDismissing else { return }
        isDismissing = true
        
        // 버튼을 누르자마자 축소 없이 바로 슬라이드 아웃 실행
        withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
            self.isBannerEntered = false
        }
        
        // 화면 밖으로 배너가 완전히 탈출하면 상위 뷰의 클로저(대기실/다시하기) 액션 실행
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            action()
        }
    }
}
