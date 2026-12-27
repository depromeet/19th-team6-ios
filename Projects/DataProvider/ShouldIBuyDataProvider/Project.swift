import ProjectDescription
import ProjectDescriptionHelpers

let project = Project.module(.shouldIBuyDataProvider, dependencies: [.shouldIBuyDomain, .network], testDependencies: [.shouldIBuyDomain, .network])
