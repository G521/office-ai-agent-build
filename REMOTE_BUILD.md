# 远程编译方案 - macOS 用户

由于 VSTO 项目只能在 Windows 上编译，以下是几种解决方案：

---

## 方案 1: GitHub Actions (推荐 ⭐)

**优点**: 免费、无需 Windows 机器、自动化

### 设置步骤

1. **推送代码到 GitHub**
   ```bash
   cd /Users/openclaw2/.openclaw/workspace/office-ai-agent
   git init
   git remote add origin https://github.com/YOUR_USERNAME/office-ai-agent.git
   git add .
   git commit -m "Initial commit"
   git push -u origin main
   ```

2. **GitHub Actions 会自动编译**
   - 每次 push 都会触发编译
   - 编译产物在 Actions 页面下载
   - 保留 30-90 天

3. **手动触发编译**
   - 进入仓库 → Actions → Build Office AI Agent
   - 点击 "Run workflow"
   - 等待完成 → 下载 artifacts

### 下载编译产物

1. 进入 GitHub 仓库的 **Actions** 标签
2. 点击最近的编译任务
3. 在页面底部下载 artifacts
4. 解压后获得完整的 DLL 文件

---

## 方案 2: Windows 虚拟机

**优点**: 可本地调试、完全控制

### Parallels Desktop (macOS)

```bash
# 1. 安装 Parallels Desktop
# https://www.parallels.com/

# 2. 安装 Windows 11 ARM 虚拟机

# 3. 在 Windows 中安装：
# - Visual Studio Community 2022
# - Office 365 (用于开发引用)

# 4. 共享 macOS 文件夹到 Windows
# 将 office-ai-agent 目录共享给 Windows

# 5. 在 Windows 中运行 build.ps1
```

### VMware Fusion (免费用于个人使用)

```bash
# 1. 下载 VMware Fusion
# https://www.vmware.com/products/fusion

# 2. 安装 Windows 11

# 3. 同上配置开发环境
```

---

## 方案 3: 远程 Windows 机器

**优点**: 性能最好、适合团队

### 使用场景

- 你有 Windows PC/Mac mini 双机
- 公司有 Windows 服务器
- 使用云 Windows (Azure/AWS)

### SSH + PowerShell 远程编译

```powershell
# 在 macOS 上通过 SSH 触发 Windows 编译
ssh user@windows-machine "cd C:\office-ai-agent && .\build.ps1"
```

---

## 方案 4: 使用官方安装包

**如果只是想用，不想编译**:

1. 访问 https://www.officeso.cn/
2. 下载最新安装包
3. 一键安装到 Office

---

## 编译产物说明

成功编译后，你会获得：

```
build_output/
├── ShareRibbon/
│   ├── ShareRibbon.dll      # 核心库
│   └── ShareRibbon.pdb
├── ExcelAi/
│   ├── ExcelAi.dll          # Excel 插件
│   └── ExcelAi.pdb
├── WordAi/
│   ├── WordAi.dll           # Word 插件
│   └── WordAi.pdb
└── PowerPointAi/
    ├── PowerPointAi.dll     # PPT 插件
    └── PowerPointAi.pdb
```

### 部署到 Windows

1. 将 `build_output` 目录复制到 Windows 机器
2. 在每台 Office 应用中注册插件
3. 或使用官方安装程序打包

---

## 快速开始 (GitHub Actions)

```bash
# 1. 创建 GitHub 仓库并推送
cd /Users/openclaw2/.openclaw/workspace/office-ai-agent
git init
git add .
git commit -m "Initial commit"
# 在 GitHub 上创建空仓库，然后：
git remote add origin https://github.com/YOUR_USERNAME/office-ai-agent.git
git push -u origin main

# 2. 等待编译完成 (约 5-10 分钟)
# 3. 下载 artifacts
```

---

**推荐**: 使用 GitHub Actions，零成本、自动化、可重复。
