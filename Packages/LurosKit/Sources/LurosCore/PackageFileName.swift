import Foundation

/// What a built package is called once it leaves a build: one rule, used by
/// the packager, a workspace's build and the share sheet alike.
///
/// The name is `<Package>-<Version>-<flavor>-<arch>.deb`, such as
/// `com.fluoxetine.luros-1.0.4-rootless-arm64.deb` or
/// `com.fluoxetine.luros-1.0.4-roothide-arm64e.deb`. The `arch` in it names
/// the bootstrap layout the package installs into: `arm64` for a rootless
/// (`/var/jb`) package, whose `Architecture` is `iphoneos-arm64`, and `arm64e`
/// for a roothide one, whose `Architecture` is `iphoneos-arm64e`. The package's
/// `Architecture` field and the slices in its binaries stay what the target
/// really is.
///
/// A package repository still takes `<Package>_<Version>_<Architecture>.deb`,
/// the name dpkg-name gives a package (`legacy`); publishing, a GitHub
/// release and the repository's index are built on it and never see the other
/// name.
///
/// Every field is checked against the characters a package file name may
/// hold, so a name is either a plain file name or nil — never a path made
/// from a field that was not checked.
public enum PackageFileName {
    /// dpkg-name's set: letters, digits and `.+-~_%`.
    private static let allowed = Set("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789.+-~_%")

    /// The epoch's colon, spelled as dpkg-name spells it.
    public static func escaped(_ version: String) -> String {
        version.replacingOccurrences(of: ":", with: "%3a")
    }

    /// The architecture suffix a distribution name carries, which is the
    /// control file's `Architecture` without its `iphoneos-` prefix: `arm64`
    /// for a rootless package, `arm64e` for a roothide one. nil for a flavor
    /// that is neither.
    public static func distributionArchitecture(flavor: String) -> String? {
        switch flavor {
        case "rootless": return "arm64"
        case "roothide": return "arm64e"
        default: return nil
        }
    }

    /// `<Package>-<Version>-<flavor>-<arch>.deb`, the name a build's package
    /// and a shared copy of it carry; `flavor` is `rootless` or `roothide`.
    /// nil when a field cannot name a file.
    public static func distribution(package: String, version: String, flavor: String) -> String? {
        guard let architecture = distributionArchitecture(flavor: flavor) else { return nil }
        return checked("\(package)-\(escaped(version))-\(flavor)-\(architecture).deb", package: package, version: version)
    }

    /// `<Package>_<Version>_<Architecture>.deb`, the name a package repository
    /// holds and a GitHub release carries. nil when a field cannot name a file.
    public static func legacy(package: String, version: String, architecture: String) -> String? {
        guard !architecture.isEmpty else { return nil }
        return checked("\(package)_\(escaped(version))_\(architecture).deb", package: package, version: version)
    }

    private static func checked(_ name: String, package: String, version: String) -> String? {
        guard !package.isEmpty, !version.isEmpty,
              !name.hasPrefix("."), name.count <= 255,
              name.dropLast(4).allSatisfy(allowed.contains)
        else { return nil }
        return name
    }
}
