import Foundation

public enum FinderTerminalCommand {
    public static let urlScheme = "finderterminal"

    private static let openHost = "open"
    private static let pathQueryItem = "path"

    public static func makeOpenRequestURL(for folderURL: URL) -> URL? {
        guard folderURL.isFileURL else {
            return nil
        }

        let normalizedPath = folderURL.standardizedFileURL.path
        guard normalizedPath.hasPrefix("/") else {
            return nil
        }

        var components = URLComponents()
        components.scheme = urlScheme
        components.host = openHost
        components.queryItems = [
            URLQueryItem(name: pathQueryItem, value: normalizedPath),
        ]
        return components.url
    }

    public static func decodeOpenRequest(from url: URL) -> URL? {
        guard url.scheme == urlScheme, url.host == openHost else {
            return nil
        }

        let components = URLComponents(url: url, resolvingAgainstBaseURL: false)
        let path = components?.queryItems?.first(where: { $0.name == pathQueryItem })?.value

        guard let path, path.hasPrefix("/") else {
            return nil
        }

        return URL(fileURLWithPath: path).standardizedFileURL
    }
}
