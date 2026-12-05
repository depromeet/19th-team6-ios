import ProjectDescription
import ProjectDescriptionHelpers

let project = Project.module(
    .ledgerFeature,
    dependencies: [.transactionDomain, .budgetDomain, .designSystem],
    hasDemo: true,
    demoDependencies: [.transactionData, .budgetData]
)
