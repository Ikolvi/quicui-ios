// Images and strings from QuicUI patches, with no app code change: `quicui release` / `quicui patch` import this
// module into the app's Swift files (-import-module), so `Image("logo")`, `UIImage(named: "logo")` and
// `NSLocalizedString("key", comment: "")` resolve to the overloads below, which look in the running patch first and
// then in the app as before. Swift picks them over the SDK's because they have no defaulted `bundle:` argument (or
// shadow the SDK's, being declared in a module that imports it). Only data is read: no swizzling, no private API.
// Without the build flag, one `@_exported import QuicUIAssets` line in any Swift file of the app does the same.
import Foundation
import QuicUI
#if canImport(SwiftUI)
import SwiftUI
#endif
#if canImport(UIKit)
import UIKit
#endif

public enum QuicUIAssets {
    /// The running patch's images and strings (an `Assets.car` and loose files), or nil: the release's. Read after
    /// `quicui_start()`, which installs the patch.
    public static let bundle: Bundle? = quicui_assets_dir().flatMap { Bundle(path: String(cString: $0)) }

    /// The patch's bundle if it has image `name`.
    static func image(_ name: String) -> Bundle? {
        guard let b = bundle else { return nil }
        #if canImport(UIKit)
        return UIImage(named: name, in: b, compatibleWith: nil) != nil ? b : nil
        #else
        return b.image(forResource: name) != nil ? b : nil
        #endif
    }

    /// `key` in the patch's `<language>.lproj/<table>.strings` for the app's current language, or nil. Only the
    /// language the app runs in counts: a patch that changes only English must not turn a French app English.
    static func string(_ key: String, table: String?) -> String? {
        guard let b = bundle, let lang = Bundle.main.preferredLocalizations.first,
              let path = b.path(forResource: table ?? "Localizable", ofType: "strings", inDirectory: nil, forLocalization: lang),
              let strings = NSDictionary(contentsOfFile: path) else { return nil }
        return strings[key] as? String
    }
}

#if canImport(SwiftUI)
extension Image {
    /// `Image("logo")`: the patch's image if it has one, else the app's.
    public init(_ name: String) {
        self.init(name, bundle: QuicUIAssets.image(name))
    }

    // Not `Image(.logo)` (Xcode's generated ImageResource symbols): SwiftUI declares that init in SwiftUICore, which
    // cannot be imported, so an overload would be ambiguous instead of preferred.
}
#endif

#if canImport(UIKit)
extension UIImage {
    /// `UIImage(named: "logo")`: the patch's image if it has one, else the app's.
    @nonobjc public convenience init?(named name: String) {
        self.init(named: name, in: QuicUIAssets.image(name), compatibleWith: nil)
    }
}
#endif

/// `NSLocalizedString("key", comment: "...")`: the patch's text for the app's language if it has one, else the app's.
public func NSLocalizedString(_ key: String, comment: String) -> String {
    QuicUIAssets.string(key, table: nil) ?? Bundle.main.localizedString(forKey: key, value: nil, table: nil)
}

/// `NSLocalizedString("key", tableName: "Catalog", comment: "...")` (another strings file or String Catalog): the same.
public func NSLocalizedString(_ key: String, tableName: String?, comment: String) -> String {
    QuicUIAssets.string(key, table: tableName) ?? Bundle.main.localizedString(forKey: key, value: nil, table: tableName)
}
