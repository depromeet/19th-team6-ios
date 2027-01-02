import SwiftUI

// MARK: - CategoryIcon + BackgroundColor

extension CategoryIcon {

    /// `CategoryIconBubble`이 아이콘 뒤에 까는 연한 색. Figma 아이콘의 주된 색과 같은 계열이다.
    var backgroundColor: Color {
        switch self {
        case .food, .living, .health: Primitive.categoryOrange100
        case .cafe, .etc, .pet: Primitive.categoryBrown100
        case .transport, .salary, .allowance, .hospital: Primitive.categoryGreen100
        case .culture, .sideIncome, .alcohol, .housing: Primitive.categoryYellow100
        case .shopping, .subscription, .date, .beauty: Primitive.categoryRed100
        case .travel, .telecom, .childcare: Primitive.categorySky100
        case .groceries: Primitive.categoryTeal100
        case .refund, .books, .exercise, .car: Primitive.categoryBlue100
        case .game, .events: Primitive.categoryPurple100
        case .education: Primitive.categoryIndigo100
        case .savings: Primitive.categoryPink100
        }
    }
}
