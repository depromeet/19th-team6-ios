import ProjectDescription
import ProjectDescriptionHelpers

let project = Project.module(.transactionDataProvider, dependencies: [.transactionDomain, .network, .dataProviderUtils, .foundationExtension])
