import ProjectDescription
import ProjectDescriptionHelpers

let project = Project.module(
    .groupHomeFeature,
    dependencies: [.groupDomain, .shouldIBuyDomain, .shouldIBuyFeature, .designSystem, .featureUtils, .foundationExtension],
    resources: ["Resources/**"],
    resourceSynthesizers: [],
    hasDemo: true,
    demoDependencies: [.groupDataProvider, .shouldIBuyDataProvider],
    testDependencies: [.groupDomain, .groupDataProvider]
)
