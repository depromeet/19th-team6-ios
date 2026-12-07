import ProjectDescription
import ProjectDescriptionHelpers

let project = Project.module(
    .ledgerFeature,
    dependencies: [.transactionDomain, .budgetDomain, .designSystem, .featureUtils, .foundationExtension],
    hasDemo: true,
    demoDependencies: [.transactionDataProvider, .budgetDataProvider]
)
