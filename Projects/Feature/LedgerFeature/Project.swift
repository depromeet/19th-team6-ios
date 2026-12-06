import ProjectDescription
import ProjectDescriptionHelpers

let project = Project.module(
    .ledgerFeature,
    dependencies: [.transactionDomain, .budgetDomain, .designSystem, .foundationExtension],
    hasDemo: true,
    demoDependencies: [.transactionData, .budgetData]
)
