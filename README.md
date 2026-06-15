# Flutter Open Lib

一个开源的 Flutter 应用，用于从 Anna's Archive 下载和阅读书籍。

![Flutter](https://img.shields.io/badge/Flutter-3.x-blue.svg)
![Dart](https://img.shields.io/badge/Dart-3.x-blue.svg)
![License](https://img.shields.io/badge/License-GPL%20v3-green.svg)

## 功能特性

### 📚 书籍搜索
- 从 Anna's Archive 搜索书籍
- 支持多种过滤条件（内容类型、文件格式、排序方式）
- 实时搜索结果展示
- **镜像站点自动切换**（解决网络访问问题）

### 📖 书籍详情
- 显示书籍详细信息（标题、作者、出版商、描述）
- 提供下载链接
- 显示相关书籍推荐

### ⬇️ 书籍下载
- 支持 PDF、EPUB、CBR、CBZ 格式
- 断点续传功能
- MD5 校验确保文件完整性
- 下载进度显示

### 📱 书籍阅读
- 内置 PDF 阅读器
- 内置 EPUB 阅读器
- 阅读进度保存和恢复
- 支持外部应用打开（MOBI、TXT、CBR、CBZ）

### 📂 本地书籍导入
- **支持格式**: PDF、EPUB、CBR、CBZ、TXT、MOBI ✨
- 单本导入
- 批量导入
- 自动计算文件 MD5 防重复导入
- 自动复制到应用存储目录

### 📚 个人图书馆
- 已下载书籍管理
- 搜索和排序功能
- **滑动删除** - 向左滑动即可删除 ✨
- **批量删除** - 长按进入多选模式 ✨
- 书籍分享

### ⚙️ 设置
- 主题切换（亮色/暗色/跟随系统）
- 阅读偏好设置（字体大小、行间距）
- 存储路径配置
- 浏览器选项配置

## 技术栈

### 核心框架
- **Flutter 3.x** - 跨平台 UI 框架
- **Dart 3.x** - 编程语言

### 状态管理
- **Riverpod 2.0** - 类型安全的状态管理
- **riverpod_annotation** - 代码生成支持

### 网络层
- **Dio** - HTTP 客户端
- **connectivity_plus** - 网络状态监听

### 数据库
- **Drift** - 类型安全的 SQLite 封装
- **shared_preferences** - 简单配置存储

### UI 组件
- **Material 3** - 现代化设计系统
- **Google Fonts** - 字体管理
- **cached_network_image** - 图片缓存

### 文件处理
- **flutter_pdfview** - PDF 阅读
- **epub_view** - EPUB 阅读
- **open_file** - 外部应用打开

### 测试框架
- **flutter_test** - 单元测试
- **mockito** - Mock 框架

## 项目结构

```
lib/
├── core/                           # 核心模块
│   ├── constants/                  # 常量定义
│   ├── errors/                     # 错误处理
│   ├── network/                    # 网络配置
│   └── theme/                      # 主题配置
├── features/                       # 功能模块
│   ├── book_search/               # 书籍搜索
│   │   ├── data/                  # 数据层
│   │   ├── domain/                # 领域层
│   │   └── presentation/          # 表现层
│   ├── book_details/              # 书籍详情
│   ├── book_download/             # 书籍下载
│   ├── book_reader/               # 书籍阅读
│   ├── my_library/                # 个人图书馆
│   ├── settings/                  # 设置
│   └── home/                      # 主页导航
├── shared/                        # 共享模块
│   ├── widgets/                   # 共享组件
│   └── services/                  # 共享服务
└── main.dart                      # 应用入口
```

## 架构设计

本项目采用 **Clean Architecture** 架构模式：

```
┌─────────────────────────────────────┐
│           Presentation Layer        │
│  ┌─────────────────────────────┐   │
│  │        UI (Flutter)          │   │
│  │  ┌─────────────────────┐   │   │
│  │  │    Pages/Widgets     │   │   │
│  │  └─────────────────────┘   │   │
│  │  ┌─────────────────────┐   │   │
│  │  │    State Management │   │   │
│  │  │    (Riverpod)       │   │   │
│  │  └─────────────────────┘   │   │
│  └─────────────────────────────┘   │
├─────────────────────────────────────┤
│           Domain Layer              │
│  ┌─────────────────────────────┐   │
│  │        Use Cases            │   │
│  │  ┌─────────────────────┐   │   │
│  │  │    Business Logic    │   │   │
│  │  └─────────────────────┘   │   │
│  │  ┌─────────────────────┐   │   │
│  │  │    Entities          │   │   │
│  │  └─────────────────────┘   │   │
│  │  ┌─────────────────────┐   │   │
│  │  │    Repository        │   │   │
│  │  │    Interfaces       │   │   │
│  │  └─────────────────────┘   │   │
│  └─────────────────────────────┘   │
├─────────────────────────────────────┤
│           Data Layer                │
│  ┌─────────────────────────────┐   │
│  │        Repositories          │   │
│  │  ┌─────────────────────┐   │   │
│  │  │    Data Sources      │   │   │
│  │  │  ┌───────────────┐ │   │   │
│  │  │  │ Remote API    │ │   │   │
│  │  │  │ (Anna's Archive)│ │   │   │
│  │  │  └───────────────┘ │   │   │
│  │  │  ┌───────────────┐ │   │   │
│  │  │  │ Local DB      │ │   │   │
│  │  │  │ (Drift/SQLite)│ │   │   │
│  │  │  └───────────────┘ │   │   │
│  │  └─────────────────────┘   │   │
│  └─────────────────────────────┘   │
└─────────────────────────────────────┘
```

## 安装和运行

### 前提条件
- Flutter SDK 3.x 或更高版本
- Dart SDK 3.x 或更高版本
- Android Studio / VS Code（推荐）

### 安装步骤

1. **克隆仓库**
   ```bash
   git clone https://github.com/hlw422/flutter_books.git
   cd flutter_books
   ```

2. **安装依赖**
   ```bash
   flutter pub get
   ```

3. **运行应用**
   ```bash
   # 在 Android 模拟器/设备上运行
   flutter run -d android
   
   # 在 iOS 模拟器/设备上运行
   flutter run -d ios
   
   # 在 Windows 上运行
   flutter run -d windows
   
   # 在 Web 上运行
   flutter run -d chrome
   ```

### 构建发布版本

```bash
# Android APK
flutter build apk --release

# Android App Bundle
flutter build appbundle --release

# iOS
flutter build ios --release

# Windows
flutter build windows --release

# Web
flutter build web --release
```

## 测试

### 运行所有测试
```bash
flutter test
```

### 运行特定测试
```bash
# 运行书籍搜索测试
flutter test test/features/book_search/

# 运行数据源测试
flutter test test/features/book_search/data/datasources/
```

### 生成测试覆盖率报告
```bash
flutter test --coverage
genhtml coverage/lcov.info -o coverage/html
open coverage/html/index.html
```

## 贡献指南

欢迎贡献！请遵循以下步骤：

1. Fork 本仓库
2. 创建功能分支 (`git checkout -b feature/AmazingFeature`)
3. 提交更改 (`git commit -m 'Add some AmazingFeature'`)
4. 推送到分支 (`git push origin feature/AmazingFeature`)
5. 创建 Pull Request

### 代码规范
- 遵循 Flutter 官方代码规范
- 使用 `flutter analyze` 检查代码质量
- 确保所有测试通过

## 支持的文件格式

| 格式 | 扩展名 | 内置阅读器 | 外部应用 | 说明 |
|------|--------|-----------|----------|------|
| PDF | `.pdf` | ✅ | ✅ | 最常见的电子书格式 |
| EPUB | `.epub` | ✅ | ✅ | 电子出版物格式 |
| MOBI | `.mobi` | ❌ | ✅ | Kindle 格式 |
| TXT | `.txt` | ❌ | ✅ | 纯文本格式 |
| CBR | `.cbr` | ❌ | ✅ | 漫画压缩包（RAR） |
| CBZ | `.cbz` | ❌ | ✅ | 漫画压缩包（ZIP） |

## 许可证

本项目采用 GPL v3 许可证 - 详见 [LICENSE](LICENSE) 文件。

## 致谢

- [Anna's Archive](https://annas-archive.se/) - 书籍资源
- [Flutter](https://flutter.dev/) - 跨平台框架
- [Riverpod](https://riverpod.dev/) - 状态管理
- [Drift](https://drift.simonbinder.eu/) - 数据库

## 联系方式

- GitHub: [hlw422](https://github.com/hlw422)
- 项目链接: [https://github.com/hlw422/flutter_books](https://github.com/hlw422/flutter_books)

---

**注意：** 本应用仅供学习和研究使用，请遵守相关法律法规。