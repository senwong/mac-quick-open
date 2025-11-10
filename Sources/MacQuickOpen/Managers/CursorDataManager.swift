import Foundation
import SQLite3

/// 管理从 Cursor 数据库读取历史记录
class CursorDataManager: ObservableObject {
    @Published var recentFolders: [RecentFolder] = []
    
    private let dbPath: String
    
    init() {
        // Cursor 数据库路径
        let homeDir = FileManager.default.homeDirectoryForCurrentUser
        self.dbPath = homeDir.appendingPathComponent("Library/Application Support/Cursor/User/globalStorage/state.vscdb").path
    }
    
    /// 从 Cursor 数据库加载最近打开的文件夹
    func loadRecentFolders() {
        var db: OpaquePointer?
        
        // 检查数据库文件是否存在
        guard FileManager.default.fileExists(atPath: dbPath) else {
            print("❌ Cursor 数据库不存在: \(dbPath)")
            DispatchQueue.main.async { [weak self] in
                self?.recentFolders = []
            }
            return
        }
        
        // 以只读模式打开数据库（避免并发冲突）
        let flags = SQLITE_OPEN_READONLY | SQLITE_OPEN_FULLMUTEX
        guard sqlite3_open_v2(dbPath, &db, flags, nil) == SQLITE_OK else {
            print("❌ 无法打开 Cursor 数据库")
            DispatchQueue.main.async { [weak self] in
                self?.recentFolders = []
            }
            return
        }
        
        defer {
            sqlite3_close(db)
        }
        
        // 查询历史记录
        let query = "SELECT value FROM ItemTable WHERE key = 'history.recentlyOpenedPathsList'"
        var statement: OpaquePointer?
        
        let prepareResult = sqlite3_prepare_v2(db, query, -1, &statement, nil)
        guard prepareResult == SQLITE_OK else {
            let errorMsg = String(cString: sqlite3_errmsg(db))
            print("❌ SQL 查询准备失败: \(errorMsg)")
            DispatchQueue.main.async { [weak self] in
                self?.recentFolders = []
            }
            return
        }
        
        defer {
            sqlite3_finalize(statement)
        }
        
        var folders: [RecentFolder] = []
        
        // 执行查询
        let stepResult = sqlite3_step(statement)
        if stepResult == SQLITE_ROW {
            if let valueData = sqlite3_column_text(statement, 0) {
                let valueString = String(cString: valueData)
                folders = parseHistoryData(valueString)
            }
        } else if stepResult != SQLITE_DONE {
            let errorMsg = String(cString: sqlite3_errmsg(db))
            print("❌ SQL 执行失败: \(errorMsg)")
        }
        
        // 过滤掉不存在的路径
        let validFolders = folders.filter { $0.exists }
        
        DispatchQueue.main.async { [weak self] in
            self?.recentFolders = validFolders
        }
        
        print("✅ 成功加载 \(validFolders.count) 个文件夹（总共 \(folders.count) 条记录）")
    }
    
    /// 解析 JSON 格式的历史记录数据
    private func parseHistoryData(_ jsonString: String) -> [RecentFolder] {
        guard let jsonData = jsonString.data(using: .utf8) else {
            print("❌ 无法转换 JSON 字符串")
            return []
        }
        
        do {
            let historyData = try JSONDecoder().decode(CursorHistoryData.self, from: jsonData)
            
            // 转换为 RecentFolder 数组，去重
            var seenPaths = Set<String>()
            var folders: [RecentFolder] = []
            
            for entry in historyData.entries {
                if let path = entry.folderPath {
                    // 去重
                    if !seenPaths.contains(path) {
                        seenPaths.insert(path)
                        folders.append(RecentFolder(path: path, workspace: entry.isWorkspace))
                    }
                }
            }
            
            return folders
        } catch {
            print("❌ JSON 解析失败: \(error)")
            // 尝试旧格式解析
            return parseLegacyFormat(jsonString)
        }
    }
    
    /// 解析旧版本的数据格式（备用）
    private func parseLegacyFormat(_ jsonString: String) -> [RecentFolder] {
        guard let jsonData = jsonString.data(using: .utf8) else {
            return []
        }
        
        do {
            if let json = try JSONSerialization.jsonObject(with: jsonData) as? [String: Any],
               let entries = json["entries"] as? [[String: Any]] {
                
                var folders: [RecentFolder] = []
                var seenPaths = Set<String>()
                
                for entry in entries {
                    var path: String?
                    
                    // 尝试从 folderUri 获取
                    if let folderUri = entry["folderUri"] as? String {
                        path = convertUriToPath(folderUri)
                    }
                    // 尝试从 workspace 获取
                    else if let workspace = entry["workspace"] as? [String: Any],
                            let configPath = workspace["configPath"] as? String {
                        path = convertUriToPath(configPath)
                    }
                    
                    if let path = path, !seenPaths.contains(path) {
                        seenPaths.insert(path)
                        let isWorkspace = entry["workspace"] != nil
                        folders.append(RecentFolder(path: path, workspace: isWorkspace))
                    }
                }
                
                return folders
            }
        } catch {
            print("❌ 旧格式解析失败: \(error)")
        }
        
        return []
    }
    
    /// 将 URI 转换为文件系统路径
    private func convertUriToPath(_ uri: String) -> String? {
        if uri.hasPrefix("file://") {
            let path = uri.replacingOccurrences(of: "file://", with: "")
            return path.removingPercentEncoding
        }
        if uri.hasPrefix("/") {
            return uri
        }
        return nil
    }
    
    /// 使用 Cursor 打开指定路径
    func openWithCursor(_ folder: RecentFolder) {
        let task = Process()
        task.launchPath = "/usr/bin/open"
        task.arguments = ["-a", "Cursor", folder.path]
        
        do {
            try task.run()
            print("✅ 正在使用 Cursor 打开: \(folder.path)")
        } catch {
            print("❌ 打开失败: \(error)")
            // 尝试使用命令行工具
            openWithCursorCLI(folder.path)
        }
    }
    
    /// 使用 Cursor 命令行工具打开
    private func openWithCursorCLI(_ path: String) {
        let task = Process()
        task.launchPath = "/usr/bin/env"
        task.arguments = ["cursor", path]
        
        do {
            try task.run()
            print("✅ 使用 cursor 命令行工具打开: \(path)")
        } catch {
            print("❌ cursor 命令行工具打开失败: \(error)")
        }
    }
}

