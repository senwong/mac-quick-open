import SwiftUI

/// 显示最近文件夹列表的视图
struct RecentFolderView: View {
    @ObservedObject var dataManager: CursorDataManager
    @State private var selectedIndex: Int = 0
    @State private var searchText: String = ""
    @FocusState private var isFocused: Bool
    @FocusState private var isSearchFocused: Bool
    
    let onSelect: (RecentFolder) -> Void
    let onClose: () -> Void
    
    /// 过滤后的文件夹列表
    private var filteredFolders: [RecentFolder] {
        if searchText.isEmpty {
            return dataManager.recentFolders
        } else {
            return dataManager.recentFolders.filter { folder in
                folder.displayName.localizedCaseInsensitiveContains(searchText) ||
                folder.displayPath.localizedCaseInsensitiveContains(searchText)
            }
        }
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // 标题栏
            HStack {
                Image(systemName: "folder.badge.gearshape")
                    .font(.system(size: 16))
                    .foregroundColor(.accentColor)
                
                Text("最近打开的项目")
                    .font(.headline)
                
                Spacer()
                
                Text("⌘⇧O")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(4)
            }
            .padding()
            .background(Color(NSColor.windowBackgroundColor))
            
            Divider()
            
            // 搜索框
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.secondary)
                    .font(.system(size: 14))
                
                TextField("搜索项目...", text: $searchText)
                    .textFieldStyle(.plain)
                    .font(.system(size: 14))
                    .focused($isSearchFocused)
                
                if !searchText.isEmpty {
                    Button(action: {
                        searchText = ""
                        // 清除后重新聚焦搜索框
                        isSearchFocused = true
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.secondary)
                            .font(.system(size: 14))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color(NSColor.controlBackgroundColor))
            .cornerRadius(6)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            
            Divider()
            
            // 文件夹列表
            if filteredFolders.isEmpty {
                // 空状态
                VStack(spacing: 16) {
                    Image(systemName: searchText.isEmpty ? "folder.badge.questionmark" : "magnifyingglass")
                        .font(.system(size: 48))
                        .foregroundColor(.secondary)
                    
                    Text(searchText.isEmpty ? "暂无最近打开的项目" : "未找到匹配的项目")
                        .font(.title3)
                        .foregroundColor(.secondary)
                    
                    Text(searchText.isEmpty ? "在 Cursor 中打开一些项目后再试" : "尝试使用其他关键词搜索")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding()
            } else {
                ScrollViewReader { proxy in
                    List(filteredFolders.indices, id: \.self) { index in
                        let folder = filteredFolders[index]
                        
                        FolderRow(
                            folder: folder,
                            isSelected: index == selectedIndex
                        )
                        .contentShape(Rectangle())
                        .onTapGesture(count: 2) {
                            // 双击打开
                            onSelect(folder)
                        }
                        .onTapGesture {
                            // 单击选中
                            selectedIndex = index
                        }
                        .id(index)
                    }
                    .listStyle(.plain)
                    .onChange(of: selectedIndex) { newValue in
                        withAnimation {
                            proxy.scrollTo(newValue, anchor: .center)
                        }
                    }
                }
            }
            
            // 底部提示栏
            if !filteredFolders.isEmpty {
                Divider()
                
                HStack(spacing: 16) {
                    Label("↑↓ 选择", systemImage: "arrow.up.arrow.down")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Label("↵ 打开", systemImage: "return")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Label("Esc 关闭", systemImage: "escape")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Spacer()
                    
                    if searchText.isEmpty {
                        Text("\(dataManager.recentFolders.count) 个项目")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    } else {
                        Text("找到 \(filteredFolders.count) / \(dataManager.recentFolders.count) 个项目")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                .padding(.horizontal)
                .padding(.vertical, 8)
                .background(Color(NSColor.windowBackgroundColor))
            }
        }
        .frame(width: 600, height: 500)
        .focused($isFocused)
        .onAppear {
            isFocused = true
            // 加载数据
            dataManager.loadRecentFolders()
            // 自动聚焦到搜索框
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                isSearchFocused = true
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .moveSelectionUp)) { _ in
            if selectedIndex > 0 {
                selectedIndex -= 1
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .moveSelectionDown)) { _ in
            if selectedIndex < filteredFolders.count - 1 {
                selectedIndex += 1
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .selectCurrentFolder)) { _ in
            if !filteredFolders.isEmpty {
                onSelect(filteredFolders[selectedIndex])
            }
        }
        .onChange(of: searchText) { _ in
            // 搜索文本改变时，重置选择到第一项
            selectedIndex = 0
        }
    }
}

/// 单个文件夹行
struct FolderRow: View {
    let folder: RecentFolder
    let isSelected: Bool
    
    var body: some View {
        HStack(spacing: 12) {
            // 文件夹图标
            Image(systemName: folder.workspace ? "folder.badge.gearshape.fill" : "folder.fill")
                .font(.system(size: 20))
                .foregroundColor(isSelected ? .white : .accentColor)
                .frame(width: 24)
            
            VStack(alignment: .leading, spacing: 4) {
                // 文件夹名称
                Text(folder.displayName)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(isSelected ? .white : .primary)
                
                // 完整路径
                Text(folder.displayPath)
                    .font(.system(size: 11))
                    .foregroundColor(isSelected ? .white.opacity(0.8) : .secondary)
                    .lineLimit(1)
            }
            
            Spacer()
            
            // 工作区标签
            if folder.workspace {
                Text("工作区")
                    .font(.caption2)
                    .foregroundColor(isSelected ? .white : .secondary)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(
                        Capsule()
                            .fill(isSelected ? Color.white.opacity(0.2) : Color.gray.opacity(0.2))
                    )
            }
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 12)
        .background(
            RoundedRectangle(cornerRadius: 6)
                .fill(isSelected ? Color.accentColor : Color.clear)
        )
        .padding(.horizontal, 4)
    }
}

#Preview {
    RecentFolderView(
        dataManager: CursorDataManager(),
        onSelect: { _ in },
        onClose: { }
    )
}

