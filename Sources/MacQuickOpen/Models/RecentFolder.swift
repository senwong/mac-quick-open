import Foundation

/// 表示最近打开的文件夹
struct RecentFolder: Identifiable {
    let id = UUID()
    let path: String
    let name: String
    let workspace: Bool
    
    /// 从路径字符串初始化
    init(path: String, workspace: Bool = false) {
        self.path = path
        self.name = URL(fileURLWithPath: path).lastPathComponent
        self.workspace = workspace
    }
    
    /// 获取显示用的文件夹名称
    var displayName: String {
        return name
    }
    
    /// 获取显示用的完整路径
    var displayPath: String {
        // 将用户主目录替换为 ~
        if path.hasPrefix(FileManager.default.homeDirectoryForCurrentUser.path) {
            return path.replacingOccurrences(
                of: FileManager.default.homeDirectoryForCurrentUser.path,
                with: "~"
            )
        }
        return path
    }
    
    /// 检查路径是否存在
    var exists: Bool {
        var isDirectory: ObjCBool = false
        let exists = FileManager.default.fileExists(atPath: path, isDirectory: &isDirectory)
        return exists && isDirectory.boolValue
    }
}

/// Cursor 数据库中的历史记录结构
struct CursorHistoryData: Codable {
    let entries: [HistoryEntry]
    
    struct HistoryEntry: Codable {
        let folderUri: String?
        let workspace: Workspace?
        let label: String?
        
        struct Workspace: Codable {
            let configPath: String?
        }
        
        /// 获取文件夹路径
        var folderPath: String? {
            // 优先使用 folderUri
            if let uri = folderUri {
                return Self.convertUriToPath(uri)
            }
            // 其次使用 workspace.configPath
            if let configPath = workspace?.configPath {
                return Self.convertUriToPath(configPath)
            }
            return nil
        }
        
        /// 将 URI 转换为文件系统路径
        private static func convertUriToPath(_ uri: String) -> String? {
            // 处理 file:// 协议
            if uri.hasPrefix("file://") {
                let path = uri.replacingOccurrences(of: "file://", with: "")
                // URL 解码（处理空格等特殊字符）
                return path.removingPercentEncoding
            }
            // 如果已经是路径格式，直接返回
            if uri.hasPrefix("/") {
                return uri
            }
            return nil
        }
        
        var isWorkspace: Bool {
            return workspace != nil
        }
    }
}

