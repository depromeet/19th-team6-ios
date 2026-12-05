import SwiftUI

/// Figma `status_badge`. 살까말까 글의 상태를 보여 주는 작은 알약.
///
/// ```swift
/// StatusBadge(.purchased)
/// StatusBadge(.purchased, label: "B 구매함")
/// ```
public struct StatusBadge: View {

    /// 글 상태.
    public enum Status: CaseIterable, Sendable {

        /// 투표중.
        case voting

        /// 구매함.
        case purchased

        /// 구매 안 함.
        case notPurchased
    }

    /// 상태.
    private let status: Status

    /// 기본 문구 대신 보여 줄 글자. 없으면 상태의 기본 문구를 쓴다.
    private let label: String?

    /// 상태 배지를 만든다. `label`을 주면 기본 문구 대신 그 글자를 보여 준다.
    public init(_ status: Status, label: String? = nil) {
        self.status = status
        self.label = label
    }

    public var body: some View {
        Text(self.label ?? self.defaultLabel)
            .typography(.caption2, weight: .semibold)
            .foregroundStyle(self.foregroundColor)
            .lineLimit(1)
            .padding(.horizontal, Space.s8)
            .padding(.vertical, Space.s2)
            .background(self.backgroundColor, in: .capsule)
    }

    /// 상태별 기본 문구.
    private var defaultLabel: String {
        switch self.status {
        case .voting: "투표중"
        case .purchased: "구매함"
        case .notPurchased: "구매 안 함"
        }
    }

    /// 상태별 글자색.
    private var foregroundColor: Color {
        switch self.status {
        case .voting: Primitive.blue600
        case .purchased: .brand700
        case .notPurchased: Primitive.red600
        }
    }

    /// 상태별 배경색.
    private var backgroundColor: Color {
        switch self.status {
        case .voting: Primitive.blue50
        case .purchased: .brand100
        case .notPurchased: Primitive.red50
        }
    }
}

#Preview {
    HStack(spacing: Space.s8) {
        ForEach(StatusBadge.Status.allCases, id: \.self) { status in
            StatusBadge(status)
        }
        StatusBadge(.purchased, label: "B 구매함")
    }
}
