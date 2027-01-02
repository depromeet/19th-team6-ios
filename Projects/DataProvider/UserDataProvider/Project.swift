import ProjectDescription
import ProjectDescriptionHelpers

let project = Project.module(
    .userDataProvider,
    dependencies: [.userDomain, .network, .dataProviderUtils],
    testDependencies: [.userDomain, .network]
)
