import CoreGraphics

// MARK: - Space

/// Figma `space/*` 변수. 간격과 여백에 쓴다.
public enum Space {

    /// `space/2`.
    public static let s2: CGFloat = 2

    /// `space/4`.
    public static let s4: CGFloat = 4

    /// `space/6`.
    public static let s6: CGFloat = 6

    /// `space/8`.
    public static let s8: CGFloat = 8

    /// `space/12`.
    public static let s12: CGFloat = 12

    /// `space/16`.
    public static let s16: CGFloat = 16

    /// `space/20`.
    public static let s20: CGFloat = 20

    /// `space/24`.
    public static let s24: CGFloat = 24

    /// `space/32`.
    public static let s32: CGFloat = 32

    /// `space/64`.
    public static let s64: CGFloat = 64
}

// MARK: - Radius

/// Figma `radius/*` 변수. 모서리 둥글기에 쓴다.
/// `radius/full`(999)은 상수로 두지 않는다. `Capsule()`을 쓴다.
public enum Radius {

    /// `radius/8`.
    public static let r8: CGFloat = 8

    /// `radius/12`.
    public static let r12: CGFloat = 12

    /// `radius/20`.
    public static let r20: CGFloat = 20

    /// `radius/24`.
    public static let r24: CGFloat = 24
}
