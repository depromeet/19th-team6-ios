import ProjectDescription
import ProjectDescriptionHelpers

let project = Project.module(
    .shouldIBuyFeature,
    dependencies: [.shouldIBuyDomain, .userDomain, .designSystem, .featureUtils, .foundationExtension],
    hasDemo: true,
    demoDependencies: [.shouldIBuyDataProvider]
)
