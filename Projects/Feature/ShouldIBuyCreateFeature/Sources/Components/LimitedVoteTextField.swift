import SwiftUI

import DesignSystem

/// 모델이 거절한 문자도 편집 중인 입력칸에서 즉시 제거한다.
struct LimitedVoteTextField: UIViewRepresentable {

    enum Style {

        case title
        case productName
    }

    let style: Style
    let value: String
    let update: (String) -> String

    func makeCoordinator() -> Coordinator {
        Coordinator(update: self.update)
    }

    func makeUIView(context: Context) -> UITextField {
        let input = UITextField()
        input.textColor = UIColor(Color.textIconPrimaryBk)
        input.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        switch self.style {
        case .title:
            input.font = UIFont(name: "Pretendard-SemiBold", size: 18) ?? .systemFont(ofSize: 18, weight: .semibold)
            input.attributedPlaceholder = NSAttributedString(
                string: "제목을 입력해주세요",
                attributes: [.foregroundColor: UIColor(Color.textIconTertiary)]
            )
        case .productName:
            input.font = UIFont(name: "Pretendard-Medium", size: 16) ?? .systemFont(ofSize: 16, weight: .medium)
            input.accessibilityLabel = "상품명 (선택)"
        }
        input.delegate = context.coordinator
        input.addTarget(
            context.coordinator,
            action: #selector(Coordinator.changed(_:)),
            for: [.editingChanged, .editingDidEnd]
        )
        return input
    }

    func updateUIView(_ input: UITextField, context: Context) {
        context.coordinator.update = self.update
        if input.markedTextRange == nil && input.text != self.value {
            input.text = self.value
        }
    }

    @MainActor
    final class Coordinator: NSObject, UITextFieldDelegate {

        var update: (String) -> String

        init(update: @escaping (String) -> String) {
            self.update = update
        }

        @objc func changed(_ input: UITextField) {
            // 한글 조합이 확정되기 전에 텍스트를 교체하면 조합이 끊긴다.
            guard input.markedTextRange == nil else { return }
            let entered = input.text ?? ""
            let accepted = self.update(entered)
            guard entered != accepted else { return }

            // UIKit의 커서 단위는 UTF-16이다. 삽입 위치 뒤의 기존 글자 수를 유지한다.
            let tail = input.selectedTextRange.map { input.offset(from: $0.end, to: input.endOfDocument) } ?? 0
            input.text = accepted
            let offset = max(0, accepted.utf16.count - tail)
            if let caret = input.position(from: input.beginningOfDocument, offset: offset) {
                input.selectedTextRange = input.textRange(from: caret, to: caret)
            }
        }

        func textFieldShouldReturn(_ textField: UITextField) -> Bool {
            textField.resignFirstResponder()
        }
    }
}
