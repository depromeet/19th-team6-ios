import ProjectDescription
import ProjectDescriptionHelpers

let project = Project.module(
    .groupHomeFeature,
    dependencies: [.shouldIBuyDomain, .shouldIBuyFeature, .designSystem, .featureUtils],
    resources: ["Resources/**"],
    hasDemo: true,
    demoDependencies: [.shouldIBuyDataProvider]
)
