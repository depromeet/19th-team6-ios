import ProjectDescription
import ProjectDescriptionHelpers

let project = Project.module(.transactionDataProvider, dependencies: [.transactionDomain, .foundationExtension])
