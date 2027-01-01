import Foundation

/// 새 그룹에 지정한 정보다. 생성 전에는 그룹 ID가 없다.
public struct GroupSubmission: Sendable {

    public static let nameLimit = 20

    /// 앞뒤 공백을 정리한 그룹 이름이다.
    public let name: String

    /// 사용자가 고른 사진이다. 기본 캐릭터를 쓰면 nil이다.
    public let photo: Data?

    /// 이름과 선택한 사진으로 생성 요청을 만든다.
    public init?(name: String, photo: Data?) {
        let name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty, name.count <= Self.nameLimit else { return nil }
        self.name = name
        self.photo = photo
    }
}
