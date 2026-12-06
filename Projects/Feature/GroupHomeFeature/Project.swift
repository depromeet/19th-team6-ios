import ProjectDescription
import ProjectDescriptionHelpers

let project = Project.module(
    .groupHomeFeature,
    dependencies: [.groupDomain, .shouldIBuyDomain, .designSystem],
    hasDemo: true,
    demoDependencies: [.groupDataProvider, .shouldIBuyDataProvider]
)
