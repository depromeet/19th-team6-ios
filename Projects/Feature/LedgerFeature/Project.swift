import ProjectDescription
import ProjectDescriptionHelpers

let project = Project.module(
    .ledgerFeature,
    dependencies: [.transactionDomain, .budgetDomain, .categoryFeature, .designSystem, .featureUtils, .foundationExtension],
    externalDependencies: ["Lottie"],
    resources: ["Resources/**"],
    resourceSynthesizers: [],
    hasDemo: true,
    demoDependencies: [.transactionDataProvider, .budgetDataProvider]
)
