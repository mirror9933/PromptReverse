# PromptReverse

> 自己Vibe Coding的屎山代码

一款 macOS 原生应用，通过视觉语言模型（Vision-Language Model）分析 AI 生成的图片，反向推理出对应的生成提示词（Prompt）。

## 功能

- **拖拽 / 粘贴即反推** — 将图片拖入窗口或从剪贴板粘贴，自动调用 LLM 解析提示词
- **多模型支持** — 内置 OfoxAI、AIHubMix、SiliconFlow、阿里百炼、DeepSeek 等多个提供商，支持自定义 OpenAI 兼容接口
- **图片分析** — 自动识别图片分辨率、格式、文件大小及 EXIF 信息，辅助模型精准推理
- **API Key 加密存储** — 所有配置以加密形式保存在本地 `~/.prompt-tool/` 目录
- **历史记录** — 过往的反推结果一键回溯
- **浮动窗口** — 支持窗口置顶，方便与浏览器或其他工具并排使用
- **响应式布局** — SwiftUI 构建，适配 macOS 14+

## 系统要求

- macOS 14.0+
- Swift 5.9+

## 快速开始

```bash
git clone https://github.com/mirror9933/PromptReverse.git
cd PromptReverse
swift build
swift run
```

或在 Xcode 中打开 `Package.swift`，选择 **PromptReverse** scheme 直接运行。

## 使用说明

1. 启动应用后，点击右上角齿轮图标进入**设置**
2. 在对应模型提供商处填入 API Key（至少配置一个）
3. 将一张 AI 生成的图片拖入窗口，或从剪贴板粘贴（Cmd+V）
4. 等待分析完成，即可看到反推出的提示词


## 常见问题

### 没有开发者证书DMG安装包如何打开？

1. 下载 `PromptReverse.dmg` 并双击挂载
2. 将 `PromptReverse.app` 拖入 `Applications` 文件夹
3. **不要直接双击打开应用**，而是右键（或 Ctrl+点击）→ **打开**
4. 在弹出的对话框中点击 **打开** 即可

或者执行 
```bash
xattr -cr /Applications/PromptReverse.app
```

## 许可

MIT License
