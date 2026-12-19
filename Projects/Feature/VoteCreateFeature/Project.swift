import ProjectDescription
import ProjectDescriptionHelpers

let project = Project.module(
    .voteCreateFeature,
    dependencies: [.groupDomain, .shouldIBuyDomain, .designSystem, .featureUtils],
    resources: ["Resources/**"], resourceSynthesizers: [],
    hasDemo: true,
    demoDependencies: [.groupDataProvider, .shouldIBuyDataProvider]
)
