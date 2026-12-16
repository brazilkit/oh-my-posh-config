# PowerShell + Oh My Posh 提示符配置

Windows Terminal 里使用的 PowerShell 7 提示符配置（Oh My Posh 主题），可跨机器复用。

最终效果（单行胶囊色块风格，类 powerlevel10k）：

```
[Windows图标][ main][⌂ ~\..\new-chat-3▸                      ✔ at 01:06:00 🕐
```

- Windows 图标块 + 路径块（蓝色圆角收尾）+ 仓库内的 Git 分支块，块与块之间直连无圆角
- 右侧：绿色 `✔`（上条命令失败变红 `✘`）+ 白底 `at HH:MM:SS 🕐` 时间块

## 目录结构

```
.
├─ install.ps1                         # 一键部署脚本（幂等，覆盖前自动备份）
├─ profile/
│  └─ Microsoft.PowerShell_profile.ps1 # PowerShell 7 profile
├─ themes/
│  └─ powerlevel10k-pill.omp.json      # Oh My Posh 主题
└─ README.md
```

## 依赖

| 组件 | 获取方式 |
| --- | --- |
| PowerShell 7 | `winget install --id Microsoft.PowerShell -e` |
| Oh My Posh | `winget install --id JanDeDobbeleer.OhMyPosh -e` |
| MesloLGS NF 字体 | https://www.nerdfonts.com/font-downloads（或 p10k 仓库的 `MesloGS NF` 四个 ttf） |
| Windows Terminal | 系统已带 |

字体必须安装并注册，否则图标/圆角会显示成方块。

## 一键部署

```powershell
cd <本仓库目录>
pwsh -ExecutionPolicy Bypass -File .\install.ps1
```

脚本做三件事：

1. 缺依赖时用 winget 安装 Oh My Posh、PowerShell 7；
2. 复制主题到 `%USERPROFILE%\.config\oh-my-posh\powerlevel10k-pill.omp.json`，写入 `%USERPROFILE%\Documents\PowerShell\Microsoft.PowerShell_profile.ps1`；
3. 修改 Windows Terminal 的 `settings.json`：默认配置设为 PowerShell、字体 `MesloLGS NF`、配色 `One Half Dark`。

所有被覆盖的文件都会先在同目录生成 `*.bak-时间戳` 备份。内容已一致时自动跳过。

## 手动部署

1. 把 `themes/powerlevel10k-pill.omp.json` 复制到 `%USERPROFILE%\.config\oh-my-posh\`；
2. 把 `profile/Microsoft.PowerShell_profile.ps1` 复制到 `%USERPROFILE%\Documents\PowerShell\Microsoft.PowerShell_profile.ps1`；
3. Windows Terminal → 设置：默认配置文件选 PowerShell，配置文件中字体改为 `MesloLGS NF`，配色方案 `One Half Dark`。

## 回滚

把备份文件改回原名覆盖即可（如 `settings.json.bak-20261217` → `settings.json`），然后新开标签页。

## 说明

- 豆包工作内置终端使用的是其沙箱内的 `pwsh -NoProfile`，不加载此配置。
- 在 PowerShell 中进入 WSL 请用 `wsl` 或 `wsl --cd '~'`，不要用 `wsl ~`（`~` 会被 PowerShell 展开成 `C:\Users\...`）。