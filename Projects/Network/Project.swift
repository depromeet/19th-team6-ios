import ProjectDescription
import ProjectDescriptionHelpers

/// PhotosUI가 사용하는 시스템 Network.framework와 헤더 경로가 충돌하지 않도록 한다.
let project = Project.module(.network, product: .staticLibrary)
