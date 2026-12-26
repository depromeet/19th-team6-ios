import ProjectDescription
import ProjectDescriptionHelpers

let project = Project.module(
    .groupHomeFeature,
    dependencies: [.groupDomain, .shouldIBuyDomain, .shouldIBuyFeature, .userDomain, .designSystem, .featureUtils],
    resources: ["Resources/**"],
    resourceSynthesizers: [],
    hasDemo: true,
    demoDependencies: [.groupDataProvider, .shouldIBuyDataProvider, .userDataProvider],
    testDependencies: [.groupDomain, .groupDataProvider]
)
