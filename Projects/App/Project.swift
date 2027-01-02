import ProjectDescription
import ProjectDescriptionHelpers

let project = Project.app(
    name: "MoongChi",
    bundleId: "com.dpm19th6team.moongchi",
    dependencies: [
        .module(.ledgerFeature),
        .module(.loginFeature),
        .module(.userDomain),
        .module(.userDataProvider),
        .module(.designSystem),
        .module(.transactionDomain),
        .module(.budgetDomain),
        .module(.transactionDataProvider),
        .module(.budgetDataProvider),
        .module(.network),
        .module(.groupHomeFeature),
        .module(.shouldIBuyCreateFeature),
        .module(.shouldIBuyFeature),
        .module(.categoryFeature),
        .module(.myPageFeature),
        .module(.groupDomain),
        .module(.shouldIBuyDomain),
        .module(.groupDataProvider),
        .module(.shouldIBuyDataProvider)
    ]
)
