import ProjectDescription
import ProjectDescriptionHelpers

let project = Project.module(.groupDataProvider, dependencies: [.groupDomain, .network], testDependencies: [.groupDomain])
