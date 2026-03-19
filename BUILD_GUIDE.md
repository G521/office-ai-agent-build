# 编译指南 - Windows 10/11

## 📋 前置要求

### 必需软件

1. **Visual Studio Community 2022** (免费)
   - 下载地址：https://visualstudio.microsoft.com/
   - 安装时必须勾选以下工作负载：
     - ✅ .NET 桌面开发
     - ✅ Visual Studio Tools for Office (VSTO)

2. **.NET Framework 4.7.2**
   - Windows 10/11 通常已预装
   - 如无，从微软官网下载

3. **Microsoft Office**
   - Office 2016 或更高版本
   - 用于 VSTO 开发引用

## 🚀 编译步骤

### 方法 1: Visual Studio (推荐)

```bash
# 1. 在 Windows 上打开解决方案
# 双击 AiHelper.sln 或在 VS 中选择 File → Open → Project/Solution

# 2. 还原 NuGet 包
# 右键解决方案 → Restore NuGet Packages
# 或执行：Tools → NuGet Package Manager → Package Manager Console
# 然后运行：Update-Package -reinstall

# 3. 选择编译配置
# 顶部工具栏选择：Release | Any CPU

# 4. 编译解决方案
# 菜单：Build → Build Solution (Ctrl+Shift+B)

# 5. 输出位置
# ShareRibbon: bin\Release\ShareRibbon.dll
# ExcelAi: ExcelAi\bin\Release\ExcelAi.dll
# WordAi: WordAi\bin\Release\WordAi.dll
# PowerPointAi: PowerPointAi\bin\Release\PowerPointAi.dll
```

### 方法 2: MSBuild 命令行

```powershell
# 在 Developer Command Prompt for VS 2022 中执行

# 1. 还原 NuGet 包
nuget restore AiHelper.sln

# 2. 编译 Release 版本
msbuild AiHelper.sln /p:Configuration=Release /p:Platform="Any CPU" /t:rebuild

# 3. 单独编译某个项目
msbuild ShareRibbon\ShareRibbon.vbproj /p:Configuration=Release
msbuild ExcelAi\ExcelAi.vbproj /p:Configuration=Release
msbuild WordAi\WordAi.vbproj /p:Configuration=Release
msbuild PowerPointAi\PowerPointAi.vbproj /p:Configuration=Release
```

## 📦 打包安装程序

### 编译 OfficeAgent 安装程序

```bash
# OfficeAgent 是 .vdproj 安装项目
# 只能在 Visual Studio 中编译

# 1. 打开 AiHelper.sln
# 2. 右键 OfficeAgent → Build
# 3. 输出位置：OfficeAgent\Release\OfficeAgent.msi
```

### 手动打包步骤

如果不想编译安装程序，可以手动打包 DLL：

```powershell
# 1. 创建发布目录
mkdir Release\OfficeAiAgent
cd Release\OfficeAiAgent

# 2. 复制编译后的 DLL
copy ..\..\ShareRibbon\bin\Release\ShareRibbon.dll .
copy ..\..\ExcelAi\bin\Release\ExcelAi.dll .
copy ..\..\WordAi\bin\Release\WordAi.dll .
copy ..\..\PowerPointAi\bin\Release\PowerPointAi.dll .

# 3. 复制依赖项
copy ..\..\packages\*\lib\net*\*.dll .

# 4. 创建注册脚本 (需要管理员权限运行)
# 参考：https://www.officeso.cn/ 官方安装说明
```

## ⚠️ 常见问题

### 1. NuGet 包还原失败

```powershell
# 清除 NuGet 缓存
nuget locals all -clear

# 重新还原
nuget restore AiHelper.sln -Source https://api.nuget.org/v3/index.json
```

### 2. VSTO 引用丢失

确保安装 Visual Studio 时勾选了 **Office 开发工具**：
- 打开 Visual Studio Installer
- 修改 → 单个组件
- 搜索 "Office" → 勾选 "Microsoft Office 开发工具"

### 3. WebView2 运行时缺失

下载并安装：https://developer.microsoft.com/microsoft-edge/webview2/

### 4. .NET Framework 版本不匹配

项目使用 .NET Framework 4.7.2，确保目标机器已安装。

## 🎯 部署到目标机器

### 方式 1: 使用官方安装包
从 https://www.officeso.cn/ 下载最新安装包

### 方式 2: 自行部署
1. 编译 Release 版本
2. 将 DLL 复制到目标目录
3. 在 Office 中注册插件 (需要管理员权限)
4. 配置 API 密钥

## 📝 输出文件清单

编译成功后，你将获得：

```
bin/Release/
├── ShareRibbon.dll          # 核心共享库
├── ShareRibbon.pdb          # 调试符号
├── ShareRibbon.xml          # XML 文档

ExcelAi/bin/Release/
├── ExcelAi.dll              # Excel 插件
├── ExcelAi.pdb
└── ExcelAi.xml

WordAi/bin/Release/
├── WordAi.dll               # Word 插件
└── ...

PowerPointAi/bin/Release/
├── PowerPointAi.dll         # PPT 插件
└── ...
```

---

**最后更新**: 2026-03-19
**项目版本**: main 分支
