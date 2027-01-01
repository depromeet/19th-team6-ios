import ProjectDescription
import ProjectDescriptionHelpers

let project = Project.module(
    .myPageFeature,
    dependencies: [.transactionDomain, .categoryFeature, .designSystem, .featureUtils],
    hasDemo: true,
    demoDependencies: [.transactionDataProvider]
)
