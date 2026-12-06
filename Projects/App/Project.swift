import ProjectDescription
import ProjectDescriptionHelpers

let project = Project.app(
    name: "MoongChi",
    dependencies: [
        .module(.ledgerFeature),
        .module(.transactionDomain),
        .module(.budgetDomain),
        .module(.transactionData),
        .module(.budgetData)
    ]
)
