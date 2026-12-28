import ProjectDescription
import ProjectDescriptionHelpers

let project = Project.module(.shouldIBuyDataProvider, dependencies: [.groupDomain, .shouldIBuyDomain, .userDomain, .network], testDependencies: [.shouldIBuyDomain, .network])
