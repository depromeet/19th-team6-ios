import ProjectDescription
import ProjectDescriptionHelpers

let project = Project.module(
    .categoryFeature,
    dependencies: [.transactionDomain, .designSystem, .featureUtils],
    hasDemo: true,
    demoDependencies: [.transactionDataProvider]
)
