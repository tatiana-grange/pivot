import Foundation
@testable import Pivot

extension Browser {
    static func fixture(_ id: String, _ name: String, path: String? = nil, opensLocalFiles: Bool = true) -> Browser {
        Browser(id: id, name: name, appURL: URL(fileURLWithPath: path ?? "/Applications/\(name).app"), opensLocalFiles: opensLocalFiles)
    }
}
