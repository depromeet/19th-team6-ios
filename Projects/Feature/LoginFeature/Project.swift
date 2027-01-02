import ProjectDescription
import ProjectDescriptionHelpers

let project = Project.module(
    .loginFeature,
    dependencies: [.designSystem, .featureUtils, .userDomain],
    resources: ["Resources/**"],
    resourceSynthesizers: [],
    hasDemo: true,
    demoDependencies: [.userDataProvider],
    testDependencies: [.userDomain]
)
