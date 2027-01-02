import SwiftUI

// MARK: - CharacterPose

/// Figma `character_moongchi`의 뭉치 포즈. 원시값은 에셋 이름이다. 쓰는 포즈만 둔다.
public enum CharacterPose: String, CaseIterable, Sendable {

    /// 갸웃하며 궁금해하는 포즈.
    case wonder = "character_wonder"

    /// 기다리거나 답을 구하는 포즈. Figma의 Thinking이다.
    case thinking = "character_thinking"

    /// 외곽선이 있는 주황 뭉치다.
    case thinkingOutlined = "character_thinking_outlined"

    /// 윙크하며 잘됐다고 알리거나 첫 시작을 권하는 포즈. Figma의 Ok다.
    case ok = "character_ok"

    /// 검정 뭉치다.
    case salkka = "character_salkka"

    /// 막혀서 더 진행할 수 없는 보라 뭉치다. 네트워크 오류에도 쓴다.
    case stop = "character_stop"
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
    ScrollView(.horizontal) {
        HStack(spacing: .s16) {
            ForEach(CharacterPose.allCases, id: \.self) { pose in
                Image(character: pose)
            }
        }
    }
    .padding(.s16)
}
