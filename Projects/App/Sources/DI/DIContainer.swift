import Foundation

/// 타입별로 만드는 방법을 등록해 두고 꺼내 쓰는 컨테이너.
@MainActor
final class DIContainer {

    /// 타입 이름별 팩토리.
    private var factories: [String: (DIContainer) -> Any] = [:]

    /// 타입을 만드는 방법을 등록한다. 같은 타입을 다시 등록하면 덮어쓴다.
    func register<Service>(_ type: Service.Type, factory: @escaping (DIContainer) -> Service) {
        self.factories[String(describing: type)] = { container in factory(container) }
    }

    /// 등록한 방법으로 만들어 돌려준다.
    func resolve<Service>(_ type: Service.Type) -> Service {
        guard let service = self.factories[String(describing: type)]?(self) as? Service else {
            fatalError("\(type)이 등록되지 않았습니다.")
        }
        return service
    }
}
