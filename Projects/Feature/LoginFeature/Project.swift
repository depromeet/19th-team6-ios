import ProjectDescription
import ProjectDescriptionHelpers

let project = Project.module(
    .loginFeature,
    dependencies: [.designSystem, .userDomain],
    resources: ["Resources/**"],
    resourceSynthesizers: [],
    hasDemo: true,
    demoDependencies: [.userDataProvider]
)
