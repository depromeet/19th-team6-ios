import ProjectDescription
import ProjectDescriptionHelpers

let project = Project.module(.budgetDomain, dependencies: [.transactionDomain, .foundationExtension])
