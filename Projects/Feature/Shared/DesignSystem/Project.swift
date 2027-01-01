import ProjectDescription
import ProjectDescriptionHelpers

let project = Project.module(
    .designSystem,
    dependencies: [.foundationExtension],
    resources: ["Resources/**"],
    resourceSynthesizers: [],
    hasDemo: true
)
