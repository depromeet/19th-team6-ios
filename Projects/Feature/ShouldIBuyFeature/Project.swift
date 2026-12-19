import ProjectDescription
import ProjectDescriptionHelpers

let project = Project.module(
    .shouldIBuyFeature,
    dependencies: [.groupDomain, .shouldIBuyDomain, .userDomain, .designSystem, .featureUtils, .foundationExtension],
    hasDemo: true,
    demoDependencies: [.groupDataProvider, .shouldIBuyDataProvider, .userDataProvider]
)
