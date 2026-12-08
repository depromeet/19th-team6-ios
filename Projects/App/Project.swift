import ProjectDescription
import ProjectDescriptionHelpers

let project = Project.app(
    name: "MoongChi",
    dependencies: [
        .module(.ledgerFeature),
        .module(.designSystem),
        .module(.transactionDomain),
        .module(.budgetDomain),
        .module(.transactionDataProvider),
        .module(.budgetDataProvider),
        .module(.shouldIBuyDomain),
        .module(.shouldIBuyDataProvider),
        .module(.shouldIBuyFeature),
        .module(.groupHomeFeature),
        .module(.groupDomain),
        .module(.shouldIBuyDomain),
        .module(.groupDataProvider),
        .module(.shouldIBuyDataProvider)
    ]
)
