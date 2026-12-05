import ProjectDescription
import ProjectDescriptionHelpers

let project = Project.module(.homeFeature, dependencies: [.greetingDomain, .designSystem], hasDemo: true)
