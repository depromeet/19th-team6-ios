import ProjectDescription
import ProjectDescriptionHelpers

let project = Project.module(
    .myPageFeature,
    dependencies: [.transactionDomain, .userDomain, .categoryFeature, .designSystem, .featureUtils],
    hasDemo: true,
    demoDependencies: [.transactionDataProvider, .userDataProvider]
)
