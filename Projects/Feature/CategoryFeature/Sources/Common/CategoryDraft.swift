import Foundation

// MARK: - CategoryDraft

/// 시트에서 입력 중인 카테고리. 추가 시트와 수정 시트가 같이 쓴다.
struct CategoryDraft: Equatable {

    /// 입력한 이름. 앞뒤 공백도 그대로 든다.
    var name: String

    /// 고른 아이콘의 키. 예: `pet`.
    var iconKey: String

    /// 저장할 이름. 입력한 이름에서 앞뒤 공백을 뺀다.
    var trimmedName: String {
        self.name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// 저장할 만큼 채웠는지. 이름이 비었거나 공백뿐이면 `false`다.
    var isComplete: Bool {
        !self.trimmedName.isEmpty
    }
}
