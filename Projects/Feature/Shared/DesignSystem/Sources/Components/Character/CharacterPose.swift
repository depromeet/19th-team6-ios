import SwiftUI

// MARK: - CharacterPose

/// Figma `character_moongchi`의 뭉치 포즈. 원시값은 에셋 이름이다. 쓰는 포즈만 둔다.
public enum CharacterPose: String, CaseIterable, Sendable {

    /// 갸웃하며 궁금해하는 포즈.
    case wonder = "character_wonder"

    /// 기다리거나 답을 구하는 포즈. Figma의 Thinking이다.
    case thinking = "character_thinking"
}

// MARK: - Image + CharacterPose

public extension Image {

    /// 뭉치 포즈 이미지를 원래 색으로 만든다. 크기를 바꾸려면 `.resizable()`을 붙인다.
    ///
    /// ```swift
    /// Image(character: .wonder)
    /// ```
    init(character pose: CharacterPose) {
        self.init(pose.rawValue, bundle: .module)
    }
}

#Preview {
    HStack(spacing: .s16) {
        ForEach(CharacterPose.allCases, id: \.self) { pose in
            Image(character: pose)
        }
    }
    .padding(.s16)
}
