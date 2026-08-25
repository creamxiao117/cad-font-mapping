# CAD 字体自动映射方案

解决 AutoCAD 打开 DWG 文件时频繁弹出"指定字体给样式"对话框的问题。

## 原理

三层防护机制：

1. **FONTALT 系统变量**：CAD 启动时自动设置替代字体为 `hztxt.shx`
2. **acad.fmp 映射规则**：将已知缺失字体精确映射到 `hztxt.shx`
3. **字体文件替身**：将常见 3 字母命名（AAA-ZZZ）直接复制为 `hztxt.shx`，覆盖未知字体

## 支持版本

- AutoCAD 2018 (R22.0)
- AutoCAD 2020 (R23.1)
- AutoCAD 2022 (R24.1)
- AutoCAD 2023 (R24.2)
- AutoCAD 2024 (R24.3)
- T20 天正建筑

## 快速开始

```powershell
# 以管理员身份运行
powershell -ExecutionPolicy Bypass -File scripts\install_font_mapping.ps1
```

## 文件结构

```
├── config/
│   └── acad.fmp/          # 各版本 acad.fmp 映射规则
├── scripts/
│   ├── acaddoc_*.lsp      # FONTALT 自动设置脚本
│   └── install_font_mapping.ps1  # 一键安装脚本
└── fonts/
    └── hztxt.shx          # 替代字体源文件
```

## 注意事项

- 安装脚本需要管理员权限
- 安装前请关闭所有 CAD 程序
- 如遇到新的未知字体（非 3 字母命名），可直接在 `acad.fmp` 中添加映射规则
- 格式：`字体名;替代字体名`
