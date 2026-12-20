import ProjectDescription
import ProjectDescriptionHelpers

let project = Project.module(
    .groupHomeFeature,
    dependencies: [.shouldIBuyDomain, .shouldIBuyFeature, .userDomain, .designSystem, .featureUtils],
    hasDemo: true,
    demoDependencies: [.groupDomain, .groupDataProvider, .shouldIBuyDataProvider, .userDataProvider]
)
