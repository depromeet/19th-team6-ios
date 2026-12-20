import ProjectDescription
import ProjectDescriptionHelpers

let project = Project.module(.groupDataProvider, dependencies: [.groupDomain, .userDomain])
