import SwiftUI

// MARK: - DSSelectionToggleStyle

/// Figma `check_box`와 `radio`. 24pt 표시와 라벨을 나란히 그리고, 켜고 끌 때 150ms 동안 겹쳐 바뀐다.
///
/// ```swift
/// Toggle("자동 저장", isOn: $isOn)
///     .toggleStyle(.dsCheckBox)
/// ```
public struct DSSelectionToggleStyle: ToggleStyle {

    /// 표시 모양.
    enum Shape {

        /// 네모 체크박스.
        case checkBox

        /// 동그란 라디오.
        case radio
    }

    /// 표시 모양.
    let shape: Shape

    public func makeBody(configuration: Configuration) -> some View {
        Button {
            configuration.isOn.toggle()
        } label: {
            HStack(spacing: Space.s8) {
                ZStack {
                    IconView(assetName: self.offAssetName, size: .s24)
                        .opacity(configuration.isOn ? 0 : 1)
                    IconView(assetName: self.onAssetName, size: .s24)
                        .opacity(configuration.isOn ? 1 : 0)
                }
                .dsAnimation(.toggle, value: configuration.isOn)
                configuration.label
                    .typography(.body3, weight: .medium)
                    .foregroundStyle(.textIconPrimaryBk)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityRepresentation {
            Toggle(isOn: configuration.$isOn) { configuration.label }
        }
    }

    /// 켜진 상태 에셋 이름.
    private var onAssetName: String {
        switch self.shape {
        case .checkBox: "comp_check_on"
        case .radio: "comp_radio_on"
        }
    }

    /// 꺼진 상태 에셋 이름.
    private var offAssetName: String {
        switch self.shape {
        case .checkBox: "comp_check_off"
        case .radio: "comp_radio_off"
        }
    }
}

public extension ToggleStyle where Self == DSSelectionToggleStyle {

    /// Figma `check_box`.
    static var dsCheckBox: DSSelectionToggleStyle { DSSelectionToggleStyle(shape: .checkBox) }

    /// Figma `radio`.
    static var dsRadio: DSSelectionToggleStyle { DSSelectionToggleStyle(shape: .radio) }
}

// MARK: - DSSwitchToggleStyle

/// Figma `switch`. 52×32 트랙 위에서 흰 손잡이가 미끄러진다.
/// Figma는 켜짐·꺼짐을 SVG 두 장으로 두지만, 손잡이가 움직이는 모션을 위해 코드로 그린다.
///
/// ```swift
/// Toggle("알림", isOn: $isOn)
///     .toggleStyle(.dsSwitch)
/// ```
public struct DSSwitchToggleStyle: ToggleStyle {

    public func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: Space.s8) {
            configuration.label
                .typography(.body3, weight: .medium)
                .foregroundStyle(.textIconPrimaryBk)
            Spacer(minLength: 0)
            Button {
                configuration.isOn.toggle()
            } label: {
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(configuration.isOn ? Color.brand500 : Color.bgDisabled)
                    Circle()
                        .fill(.bgWt)
                        .frame(width: 28, height: 28)
                        .shadow(color: .black.opacity(0.12), radius: 2, y: 2)
                        .padding(.leading, configuration.isOn ? 22 : 2)
                }
                .frame(width: 52, height: 32)
                .dsAnimation(.toggle, value: configuration.isOn)
            }
            .buttonStyle(.plain)
        }
        .accessibilityRepresentation {
            Toggle(isOn: configuration.$isOn) { configuration.label }
        }
    }
}

public extension ToggleStyle where Self == DSSwitchToggleStyle {

    /// Figma `switch`.
    static var dsSwitch: DSSwitchToggleStyle { DSSwitchToggleStyle() }
}

#Preview {
    @Previewable @State var isChecked = true
    @Previewable @State var isRadioOn = false
    @Previewable @State var isSwitchOn = true
    VStack(alignment: .leading, spacing: Space.s16) {
        Toggle("체크박스", isOn: $isChecked)
            .toggleStyle(.dsCheckBox)
        Toggle("라디오", isOn: $isRadioOn)
            .toggleStyle(.dsRadio)
        Toggle("스위치", isOn: $isSwitchOn)
            .toggleStyle(.dsSwitch)
    }
    .padding(Space.s20)
}
