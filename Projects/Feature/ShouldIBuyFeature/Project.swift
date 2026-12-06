import ProjectDescription
import ProjectDescriptionHelpers

let project = Project.module(
    .shouldIBuyFeature,
    dependencies: [.shouldIBuyDomain, .designSystem],
    hasDemo: true,
    demoDependencies: [.shouldIBuyDataProvider]
)
