import ProjectDescription
import ProjectDescriptionHelpers

let project = Project.module(
    .groupHomeFeature,
    dependencies: [.groupDomain, .shouldIBuyDomain, .designSystem, .featureUtils],
    hasDemo: true,
    demoDependencies: [.groupDataProvider, .shouldIBuyDataProvider, .shouldIBuyFeature]
)
