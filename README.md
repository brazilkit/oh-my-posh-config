# PowerShell + Oh My Posh 提示符配置

Windows Terminal 里使用的 PowerShell 7 提示符配置（Oh My Posh 主题），可跨机器复用。

最终效果（单行胶囊色块风格，类 powerlevel10k）：



```
[Windows图标][ main][⌂ ~\..\new-chat-3▸                      ✔ at 01:06:00 🕐
```



* Windows 图标块 + 路径块（蓝色圆角收尾）+ 仓库内的 Git 分支块，块与块之间直连无圆角

* 右侧：绿色 `✔`（上条命令失败变红 `✘`）+ 白底 `at HH:MM:SS 🕐` 时间块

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



| 组件               | 获取方式                                                                                                                 |
| ---------------- | -------------------------------------------------------------------------------------------------------------------- |
| PowerShell 7     | `winget install --id Microsoft.PowerShell -e`                                                                        |
| Oh My Posh       | `winget install --id JanDeDobbeleer.OhMyPosh -e`                                                                     |
| MesloLGS NF 字体   | [https://www.nerdfonts.com/font-downloads](https://www.nerdfonts.com/font-downloads)（或 p10k 仓库的 `MesloGS NF` 四个 ttf） |
| Windows Terminal | 系统已带                                                                                                                 |

字体必须安装并注册，否则图标 / 圆角会显示成方块。

## 一键部署



```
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

## 常用 Linux 命令与 PowerShell 替代

PowerShell 在 Windows 上自带了一批 Unix 风格别名（`ls`、`cat`、`cp`、`mv`、`rm`、`pwd`、`sleep`、`man`、`kill`、`ps` 等），但**参数写法是 PowerShell 风格，不是原版 Linux 选项**，例如 `ls -la`、`rm -rf`、`cat -n` 都不能直接照搬。下表列出常见命令对应的 PowerShell 原生写法。

### 文件与目录



| Linux 命令                       | PowerShell 替代                                                                                                 | 说明                              |
| ------------------------------ | ------------------------------------------------------------------------------------------------------------- | ------------------------------- |
| `ls` / `ls -a`                 | `Get-ChildItem`（别名 `ls`、`dir`、`gci`）、`ls -Force`                                                              | `-Force` 显示隐藏文件                 |
| `ls -l`                        | `Get-ChildItem \| Format-Table Mode,Length,LastWriteTime,Name` 或 `ls \| Format-List`                          |                                 |
| `cat`                          | `Get-Content`（别名 `cat`、`type`、`gc`）                                                                           |                                 |
| `cat -n`                       | `Get-Content -Number`（PS7）或 `Get-Content \| ForEach-Object -Begin {$i=0} -Process {"{0,5} {1}" -f (++$i),$_}` |                                 |
| `cd` / `pwd`                   | `Set-Location`（`cd`）、`Get-Location`（`pwd`）                                                                    | 返回上一个目录用 `Pop-Location`（`popd`） |
| `cp` / `cp -r`                 | `Copy-Item`（`cp`、`copy`），递归会自动进行                                                                              | 参数是 `-Recurse`、`-Force`         |
| `mv`                           | `Move-Item`（`mv`）                                                                                             |                                 |
| `rm` / `rm -rf`                | `Remove-Item`（`rm`）、`Remove-Item -Recurse -Force`                                                             | 没有 `-rf` 这种组合写法                 |
| `mkdir -p`                     | `New-Item -ItemType Directory`（`mkdir`、`md`），可加 `-Force`                                                      | `mkdir -Force` 相当于 `-p`         |
| `touch`                        | `New-Item -ItemType File -Force`；只更新时间戳：`(Get-Item f).LastWriteTime = Get-Date`                               |                                 |
| `tree`                         | `tree.com /F`（系统自带）或 `Get-ChildItem -Recurse`                                                                 |                                 |
| `stat`                         | `Get-Item xx \| Format-List *`                                                                                |                                 |
| `ln -s`                        | `New-Item -ItemType SymbolicLink -Path 链接 -Target 目标`                                                         | 需要管理员或开启开发者模式                   |
| `find . -name "*.log"`         | `Get-ChildItem -Recurse -Filter *.log`                                                                        | 按条件筛用 `Where-Object`            |
| `find . -name "*.log" -delete` | `Get-ChildItem -Recurse -Filter *.log \| Remove-Item`                                                         |                                 |
| `du -sh`                       | `(Get-ChildItem -Recurse -File \| Measure-Object Length -Sum).Sum / 1MB`                                      |                                 |
| `df -h`                        | `Get-PSDrive -PSProvider FileSystem` 或 `Get-Volume`                                                           |                                 |
| `chmod` / `chown`              | `icacls`、`attrib`                                                                                             | Windows 没有 Unix 权限位，权限用 ACL     |
| `file`                         | `Get-Item xx` / 看扩展名                                                                                          | 无原生等价                           |
| `diff`                         | `Compare-Object`（比较对象）或 `git diff`                                                                            | 输出格式和 `diff` 不同                 |
| `md5sum` / `sha256sum`         | `Get-FileHash -Algorithm MD5` / `-Algorithm SHA256`                                                           | `-Algorithm` 省略时默认 SHA256       |
| `zip` / `unzip`                | `Compress-Archive` / `Expand-Archive`                                                                         |                                 |
| `tar`                          | `tar.exe`                                                                                                     | Windows 10+ 自带                  |
| `rsync`                        | `robocopy 源 目标 /MIR`                                                                                          |                                 |
| `open` / `xdg-open`            | `Invoke-Item .` 或 `explorer .`                                                                                |                                 |
| `pbcopy` / `xclip`             | `Set-Clipboard` / `Get-Clipboard`                                                                             |                                 |

### 文本处理



| Linux 命令                 | PowerShell 替代                                                                          | 说明                             |
| ------------------------ | -------------------------------------------------------------------------------------- | ------------------------------ |
| `grep` / `grep -r`       | `Select-String`（别名 `sls`）；递归加 `Get-ChildItem -Recurse \| Select-String`                | 默认不区分大小写；更快可用 `rg`             |
| `head -n 20`             | `Get-Content -TotalCount 20`（`-First 20`）                                              |                                |
| `tail -n 20` / `tail -f` | `Get-Content -Tail 20` / `Get-Content -Wait -Tail 20`                                  |                                |
| `less`                   | `Get-Content xx \| Out-Host -Paging`                                                   |                                |
| `wc -l`                  | `(Get-Content xx).Count` 或 `Get-Content xx \| Measure-Object -Line -Word -Character`   |                                |
| `sort`                   | `Sort-Object`                                                                          | 注意 cmd 里的 `sort.exe` 是另一个东西    |
| `uniq`                   | `Sort-Object \| Get-Unique`                                                            | 需要先排序                          |
| `cut -d, -f1`            | `ForEach-Object { ($_ -split ',')[0] }`                                                |                                |
| `tr` / 替换                | `-replace '正则','替换'`、`.Replace('a','b')`                                               |                                |
| `sed 's/a/b/'`           | `(Get-Content xx) -replace 'a','b' \| Set-Content xx`                                  | 无原地编辑参数，需要先读再写                 |
| `awk`                    | 没有直接等价；用 `ForEach-Object`、`Import-Csv`、`ConvertFrom-StringData`                        | 复杂文本处理可用 `rg` 或 Git Bash 的 awk |
| `xargs`                  | `ForEach-Object`；并行用 PS7 的 `ForEach-Object -Parallel`                                  |                                |
| `tee`                    | `Tee-Object`（`tee`）                                                                    |                                |
| `echo`                   | `Write-Output`（`echo`）                                                                 |                                |
| `env`                    | `Get-ChildItem Env:` 或 `$env:NAME`                                                     |                                |
| `export NAME=x`          | `$env:NAME = 'x'`（仅当前会话）；永久：`[Environment]::SetEnvironmentVariable('NAME','x','User')` | 改完系统级需重开终端                     |
| `source ~/.bashrc`       | `. $PROFILE`                                                                           |                                |
| `alias`                  | `Get-Alias` / `Set-Alias`，持久化写进 `$PROFILE` 或定义 function                                |                                |
| `history`                | `Get-History`（`h`）                                                                     | 交互历史是 PSReadLine 管理的，Ctrl+R 搜索 |
| `clear`                  | `Clear-Host`（`cls`、`clear`）                                                            |                                |
| `man`                    | `Get-Help`（`man`）                                                                      |                                |
| `seq 1 10`               | `1..10`                                                                                |                                |
| `base64`                 | `[Convert]::ToBase64String([IO.File]::ReadAllBytes('xx'))` 或 `certutil -encode`        |                                |
| `jq`                     | `ConvertFrom-Json` / `ConvertTo-Json`                                                  | 复杂过滤可装 `jq`                    |

### 进程、系统与网络



| Linux 命令                        | PowerShell 替代                                                                               | 说明                                                                       |
| ------------------------------- | ------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------ |
| `ps aux` / `ps`                 | `Get-Process`（`ps`、`gps`）                                                                   |                                                                          |
| `top`                           | `Get-Process \| Sort-Object CPU -Descending \| Select-Object -First 10`                     | 或用任务管理器                                                                  |
| `kill <pid>`                    | `Stop-Process -Id <pid>`（`kill`）                                                            |                                                                          |
| `killall name`                  | `Stop-Process -Name name`                                                                   |                                                                          |
| `jobs` / `&` / `fg`             | `Start-Job`、`Get-Job`、`Receive-Job`；`Start-Process` 起独立进程                                   | PowerShell 后台作业机制和 bash 的作业控制不同                                          |
| `systemctl status/start/stop`   | `Get-Service` / `Start-Service` / `Stop-Service` / `Restart-Service`                        |                                                                          |
| `whoami` / `hostname` / `date`  | 原生命令可直接用                                                                                    |                                                                          |
| `uptime`                        | `(Get-CimInstance Win32_OperatingSystem).LastBootUpTime`                                    |                                                                          |
| `free -h`                       | `Get-CimInstance Win32_OperatingSystem \| Select TotalVisibleMemorySize,FreePhysicalMemory` |                                                                          |
| `ip a` / `ifconfig`             | `ipconfig` / `Get-NetIPConfiguration`                                                       |                                                                          |
| `netstat -tulnp`                | `Get-NetTCPConnection -State Listen`                                                        |                                                                          |
| `dig` / `nslookup`              | `Resolve-DnsName` / `nslookup`                                                              |                                                                          |
| `ping` / `curl` / `ssh` / `scp` | Windows 自带 `ping.exe`、`curl.exe`、`ssh.exe`、`scp.exe`                                        | 注意 Windows PowerShell 5.1 里 `curl` 是 `Invoke-WebRequest` 的别名，PS7 里已移除该别名 |
| `wget`                          | `Invoke-WebRequest -Uri <url> -OutFile <文件>` 或 `curl.exe -O <url>`                          |                                                                          |
| `crontab -e`                    | 任务计划程序，或 `Register-ScheduledTask`                                                           |                                                                          |
| `sudo`                          | 开管理员终端，或 `Start-Process -Verb RunAs`（gsudo 可模拟 `sudo`）                                      |                                                                          |
| `apt` / `yum` / `brew`          | `winget`（系统自带）/ `scoop` / `choco`                                                           |                                                                          |

### 想保留 Linux 习惯时的现代替代工具

`winget` 可直接安装，装完用法和 Unix 版基本一致，且更快、更好看：



| 工具            | 替代            | 安装                                               |
| ------------- | ------------- | ------------------------------------------------ |
| `rg`（ripgrep） | `grep -r`     | `winget install --id BurntSushi.ripgrep.MSVC -e` |
| `fd`          | `find`        | `winget install --id sharkdp.fd -e`              |
| `bat`         | `cat`（带语法高亮）  | `winget install --id sharkdp.bat -e`             |
| `eza`         | `ls`（彩色、图标、树） | `winget install --id eza-community.eza -e`       |
| `zoxide`      | 智能 `cd`       | `winget install --id ajeetdsouza.zoxide -e`      |
| `fzf`         | 模糊查找          | `winget install --id junegunn.fzf -e`            |
| `delta`       | `git diff` 美化 | `winget install --id dandavison.delta -e`        |
| `jq`          | JSON 处理       | `winget install --id jqlang.jq -e`               |

## 说明



* 豆包工作内置终端使用的是其沙箱内的 `pwsh -NoProfile`，不加载此配置。

* 在 PowerShell 中进入 WSL 请用 `wsl` 或 `wsl --cd '~'`，不要用 `wsl ~`（`~` 会被 PowerShell 展开成 `C:\Users\...`）。