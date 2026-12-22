import ProjectDescription
import ProjectDescriptionHelpers

let project = Project.module(.budgetDataProvider, dependencies: [.budgetDomain, .transactionDomain, .network, .dataProviderUtils, .foundationExtension])
