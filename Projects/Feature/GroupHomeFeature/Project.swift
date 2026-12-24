import ProjectDescription
import ProjectDescriptionHelpers

let project = Project.module(
    .groupHomeFeature,
    dependencies: [.shouldIBuyDomain, .shouldIBuyFeature, .shouldIBuyCreateFeature, .userDomain, .designSystem, .featureUtils],
    hasDemo: true,
    demoDependencies: [.shouldIBuyDataProvider, .userDataProvider]
)
