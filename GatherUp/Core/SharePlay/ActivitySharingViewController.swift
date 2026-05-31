//
//  ActivitySharingViewController.swift
//  GatherUp
//
//  Created by 채유성 on 5/30/26.
//
//  GroupActivitySharingController(Apple 공식 SharePlay 초대 및 연락처 picker UI)를 화면에 보여주기 위한 코드

import SwiftUI
import UIKit
import GroupActivities

// SwiftUI에는 SharePlay 초대창 컴포넌트가 없기 때문에 UIViewControllerRepresentable 프로토콜을 사용하여 UIKit의 뷰컨트롤러를 SwiftUI에서 쓸 수 있도록 매핑
struct ActivitySharingViewController: UIViewControllerRepresentable {
    
    // 외부에 선언된 고유 SharePlay 액티비티 주입 수신
    let activity: GatherUpActivity
    
    /// UIKit 뷰컨트롤러를 생성하여 SwiftUI 레이어에 매핑하는 메서드
    func makeUIViewController(context: Context) -> UIViewController {
        do {
            // Apple 공식 SharePlay 초대/연락처 피커 뷰컨트롤러 초기화 시도
            let controller = try GroupActivitySharingController(activity)
            return controller
        } catch {
            print("GroupActivitySharingController 초기화 실패: \(error.localizedDescription)")
            
            // 실패 시 빈 UIViewController를 반환하여 앱이 크래시(강제종료)되는 현상 방지
            let fallbackController = UIViewController()
            
            // 디버깅 화면 처리
            fallbackController.view.backgroundColor = .systemBackground
            return fallbackController
        }
    }
    
    // SwiftUI view의 상태가 업데이트될 때 호출되는 메서드 (무조건 선언해야 하므로 일단 작성해두고 내용은 비워둠)
    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {
        // 프로토타입 단계 및 정밀 상태 추적 시 해당 부분에 코드 작성 가능
    }
}
