import ProjectDescription
import ProjectDescriptionHelpers

let project = Project.module(.groupDataProvider, dependencies: [.groupDomain, .dataProviderUtils, .network], testDependencies: [.groupDomain])
