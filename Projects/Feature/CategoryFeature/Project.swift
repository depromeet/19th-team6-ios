import ProjectDescription
import ProjectDescriptionHelpers

let project = Project.module(
    .categoryFeature,
    dependencies: [.transactionDomain, .designSystem],
    hasDemo: true,
    demoDependencies: [.transactionDataProvider]
)
