import ProjectDescription
import ProjectDescriptionHelpers

let project = Project.module(.budgetDataProvider, dependencies: [.budgetDomain, .network, .dataProviderUtils, .foundationExtension])
