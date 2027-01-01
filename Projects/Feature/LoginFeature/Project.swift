import ProjectDescription
import ProjectDescriptionHelpers

let project = Project.module(
    .loginFeature,
    dependencies: [.designSystem],
    resources: ["Resources/**"],
    resourceSynthesizers: [],
    hasDemo: true
)
