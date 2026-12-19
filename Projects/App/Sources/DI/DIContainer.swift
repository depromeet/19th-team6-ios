import Foundation

/// 타입별로 만드는 방법을 등록해 두고 꺼내 쓰는 컨테이너.
@MainActor
final class DIContainer {

    /// 타입 이름별 팩토리.
    private var factories: [String: (DIContainer) -> Any] = [:]

    /// 타입을 만드는 방법을 등록한다. 같은 타입을 두 번 등록하면 멈춘다.
    func register<Service>(_ type: Service.Type, factory: @escaping (DIContainer) -> Service) {
        let key = String(describing: type)
        guard self.factories[key] == nil else {
            fatalError("\(type)이 이미 등록되어 있습니다.")
        }
        self.factories[key] = factory
    }

    /// 등록한 방법으로 만들어 돌려준다.
    func resolve<Service>(_ type: Service.Type) -> Service {
        guard let service = self.factories[String(describing: type)]?(self) as? Service else {
            fatalError("\(type)이 등록되지 않았습니다.")
        }
        return service
    }
}
