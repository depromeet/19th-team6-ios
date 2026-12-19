import ProjectDescription
import ProjectDescriptionHelpers

let project = Project.module(
    .groupHomeFeature,
    dependencies: [.groupDomain, .shouldIBuyDomain, .shouldIBuyFeature, .userDomain, .designSystem, .featureUtils],
    hasDemo: true,
    demoDependencies: [.groupDataProvider, .shouldIBuyDataProvider, .userDataProvider]
)
