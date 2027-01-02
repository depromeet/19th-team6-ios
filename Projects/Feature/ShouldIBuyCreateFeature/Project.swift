import ProjectDescription
import ProjectDescriptionHelpers

let project = Project.module(
    .shouldIBuyCreateFeature,
    dependencies: [.groupDomain, .shouldIBuyDomain, .designSystem, .featureUtils, .foundationExtension],
    hasDemo: true,
    demoDependencies: [.groupDataProvider, .shouldIBuyDataProvider],
    testDependencies: [.groupDomain, .shouldIBuyDomain, .featureUtils]
)
