import ProjectDescription
import ProjectDescriptionHelpers

let project = Project.module(
    .groupHomeFeature,
    dependencies: [.shouldIBuyDomain, .shouldIBuyFeature, .designSystem, .featureUtils],
    hasDemo: true,
    demoDependencies: [.shouldIBuyDataProvider]
)
