import ProjectDescription
import ProjectDescriptionHelpers

let project = Project.app(
    name: "MoongChi",
    dependencies: [
        .module(.homeFeature),
        .module(.greetingDomain),
        .module(.greetingData),
        .module(.shouldIBuyDomain),
        .module(.shouldIBuyData),
        .module(.shouldIBuyFeature)
    ]
)
