import ProjectDescription
import ProjectDescriptionHelpers

let project = Project.module(
    .shouldIBuyFeature,
    dependencies: [.shouldIBuyDomain, .designSystem, .featureUtils],
    hasDemo: true,
    demoDependencies: [.shouldIBuyDataProvider]
)
