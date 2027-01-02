import SwiftUI

// MARK: - LoginMotion

/// 전환 시안의 레이어별 키프레임을 초 단위로 계산한다.
struct LoginMotion {

    /// Figma 반복 구간에서 정지 시간을 제외한 마지막 프레임이다.
    static let end = LoginMotion(elapsed: 1.5)

    /// 시작 후 지난 시간이다.
    let elapsed: Double

    /// 버튼이 제자리에 도착한 뒤에만 입력을 받는다.
    var canInteract: Bool { self.elapsed >= Constant.actions.upperBound }

    /// 버튼 묶음이 아래에서 올라오는 진행률이다.
    var buttonProgress: CGFloat { self.progress(Constant.actions, curve: Constant.ease) }

    /// 버튼이 이동보다 먼저 완전히 보인다.
    var buttonOpacity: Double { self.progress(Constant.actionsFade, curve: Constant.ease) }

    /// 슬로건은 최종 위치에서 나타난다.
    var copyOpacity: Double { self.progress(Constant.copyFade, curve: Constant.ease) }

    /// 로고와 흰 배경은 첫 캐릭터와 함께 출발한다.
    var mainProgress: CGFloat { self.movement(after: Constant.start) }

    /// 캐릭터별 출발 시각에 맞춰 이동과 회전, 확대를 동기화한다.
    func movement(after start: Double) -> CGFloat {
        self.move(start ... (start + Constant.travel))
    }

    /// 말풍선이 커지는 첫 구간에만 투명도를 바꾼다.
    func bubbleOpacity(after start: Double) -> Double {
        self.progress(start ... (start + Constant.fade), curve: .linear)
    }

    /// 꼬리를 고정한 채 크게 튀었다가 작아지고 원래 크기로 돌아온다.
    func bubbleScale(after start: Double) -> CGFloat {
        let peak = start + Constant.grow
        let dip = peak + Constant.shrink
        let finish = dip + Constant.settle
        return Constant.initial
            + (Constant.peak - Constant.initial) * self.progress(start ... peak, curve: Constant.pop)
            + (Constant.dip - Constant.peak) * self.progress(peak ... dip, curve: Constant.bounce)
            + (1 - Constant.dip) * self.progress(dip ... finish, curve: Constant.bounce)
    }

    /// 가입 완료에서도 로그인과 같은 이동 곡선을 사용한다.
    func move(_ range: ClosedRange<Double>) -> Double {
        self.progress(range, curve: Constant.move)
    }

    /// 가입 문구와 버튼에 로그인과 같은 감속 곡선을 사용한다.
    func fade(_ range: ClosedRange<Double>) -> Double {
        self.progress(range, curve: Constant.ease)
    }

    /// 구간 밖에서는 첫 값이나 끝 값을 유지한다.
    private func progress(_ range: ClosedRange<Double>, curve: UnitCurve) -> Double {
        if self.elapsed <= range.lowerBound { return 0 }
        if self.elapsed >= range.upperBound { return 1 }
        return curve.value(at: (self.elapsed - range.lowerBound) / (range.upperBound - range.lowerBound))
    }
}

// MARK: - Constant

/// Figma 전환 프레임의 시간과 보간 곡선이다.
private enum Constant {

    static let start = 0.300
    static let travel = 0.750
    static let actions = 0.777 ... 1.220
    static let actionsFade = 0.777 ... 1.118
    static let copyFade = 0.811 ... 1.152

    static let fade = 0.050
    static let grow = 0.200
    static let shrink = 0.110
    static let settle = 0.100
    static let initial = 0.01
    static let peak = 1.14
    static let dip = 0.96

    static let move = UnitCurve.bezier(startControlPoint: .init(x: 0.4, y: 0), endControlPoint: .init(x: 0.15, y: 1))
    static let ease = UnitCurve.bezier(startControlPoint: .init(x: 0.25, y: 0.1), endControlPoint: .init(x: 0.25, y: 1))
    static let pop = UnitCurve.bezier(startControlPoint: .init(x: 0.2, y: 0.7), endControlPoint: .init(x: 0.3, y: 1))
    static let bounce = UnitCurve.bezier(startControlPoint: .init(x: 0.4, y: 0), endControlPoint: .init(x: 0.6, y: 1))
}
