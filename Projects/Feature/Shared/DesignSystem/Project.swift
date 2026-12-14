import ProjectDescription
import ProjectDescriptionHelpers

let project = Project.module(
    .designSystem,
    resources: ["Resources/**"],
    resourceSynthesizers: [],
    hasDemo: true,
    demoDependencies: [.foundationExtension]
)
