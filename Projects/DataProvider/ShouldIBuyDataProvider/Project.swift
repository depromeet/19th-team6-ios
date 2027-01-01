import ProjectDescription
import ProjectDescriptionHelpers

let project = Project.module(.shouldIBuyDataProvider, dependencies: [.groupDomain, .shouldIBuyDomain, .userDomain, .dataProviderUtils, .network], testDependencies: [.shouldIBuyDomain, .userDomain, .network])
