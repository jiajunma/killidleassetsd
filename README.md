# killidleassetsd

A macOS daemon that automatically kills the `idleassetsd` process to stop it from eating your mobile data.

## The Problem

macOS runs a background process called `idleassetsd` (Idle Assets Daemon) that silently downloads screensavers, wallpapers, and other "idle assets" from Apple's servers — without asking you.

This process has no off switch. Even if you disable aerial screensavers in System Settings, `idleassetsd` keeps running and downloading. It is managed by `launchd`, so even if you manually kill it, macOS restarts it within seconds.

If you're on a metered connection, this is a disaster. The author's China Mobile data plan was completely drained by this single process running in the background. Gigabytes of mobile data, gone — all for screensaver videos nobody asked for.

## How It Works

`killidleassetsd` is a lightweight shell daemon that runs a simple loop:

1. Every **0.5 seconds**, check if `idleassetsd` is running (`pgrep`)
2. If found, **kill it immediately** (`kill -9`)
3. Repeat forever

Since macOS will keep restarting `idleassetsd` via `launchd`, we keep killing it. The process never stays alive long enough to download anything.

The daemon auto-starts on boot via a cron `@reboot` job, so you install it once and forget about it.

## Install

### Option 1: Install from source

```bash
git clone https://github.com/jiajunma/killidleassetsd.git
cd killidleassetsd
sudo ./install.sh
```

This copies the tool to `/usr/local/bin/` and sets up a cron `@reboot` entry to start it automatically on boot.

### Option 2: Install from .pkg

```bash
# Build the package
./build_pkg.sh

# Install via command line
sudo installer -pkg dist/killidleassetsd.pkg -target /

# Or double-click dist/killidleassetsd.pkg to install via GUI
```

## Usage

```bash
sudo killidleassetsd start     # Start the daemon
sudo killidleassetsd stop      # Stop the daemon
sudo killidleassetsd restart   # Restart the daemon
sudo killidleassetsd status    # Check if running
sudo killidleassetsd run       # Run in foreground (for debugging)
```

## Uninstall

```bash
sudo ./uninstall.sh
```

Or manually:

```bash
sudo killidleassetsd stop
sudo crontab -l | grep -v killidleassetsd | sudo crontab -
sudo rm /usr/local/bin/killidleassetsd
```

## Log

Kill events are logged to `/var/log/killidleassetsd.log`:

```
2026-03-23 10:15:03 killed idleassetsd pid=1234
2026-03-23 10:15:03 killed idleassetsd pid=1235
```

## Requirements

- macOS (tested on Sonoma 14.x)
- Root access (`sudo`)

---

# killidleassetsd（中文说明）

一个 macOS 守护进程，自动杀掉 `idleassetsd`，防止它偷跑你的流量。

## 问题背景

macOS 有一个叫 `idleassetsd`（Idle Assets Daemon）的后台进程，会在你不知情的情况下悄悄从 Apple 服务器下载屏保、壁纸等"空闲资源"。

这个进程没有关闭开关。即使你在系统设置里关掉了航拍屏保，`idleassetsd` 照样运行、照样下载。它由 `launchd` 管理，你手动 kill 掉之后，macOS 几秒钟内就会把它重新拉起来。

如果你用的是移动数据（手机热点），这就是灾难。作者的中国移动流量套餐就是被这个进程在后台吃光的——好几个 G 的流量，全浪费在了没人要看的屏保视频上。

## 工作原理

`killidleassetsd` 是一个轻量级 shell 守护进程，运行一个简单循环：

1. 每 **0.5 秒**检查 `idleassetsd` 是否在运行（`pgrep`）
2. 发现就立刻杀掉（`kill -9`）
3. 循环往复

macOS 会不断通过 `launchd` 重启 `idleassetsd`，我们就不断杀掉它。进程活不过半秒，来不及下载任何东西。

守护进程通过 cron `@reboot` 开机自启，安装一次后无需再管。

## 安装

### 方式一：从源码安装

```bash
git clone https://github.com/jiajunma/killidleassetsd.git
cd killidleassetsd
sudo ./install.sh
```

会将工具复制到 `/usr/local/bin/`，并在 root crontab 中添加 `@reboot` 条目实现开机自启。

### 方式二：.pkg 安装包

```bash
# 构建安装包
./build_pkg.sh

# 命令行安装
sudo installer -pkg dist/killidleassetsd.pkg -target /

# 或者双击 dist/killidleassetsd.pkg 通过图形界面安装
```

## 使用

```bash
sudo killidleassetsd start     # 启动守护进程
sudo killidleassetsd stop      # 停止
sudo killidleassetsd restart   # 重启
sudo killidleassetsd status    # 查看状态
sudo killidleassetsd run       # 前台运行（调试用）
```

## 卸载

```bash
sudo ./uninstall.sh
```

## 日志

kill 事件记录在 `/var/log/killidleassetsd.log`：

```
2026-03-23 10:15:03 killed idleassetsd pid=1234
2026-03-23 10:15:03 killed idleassetsd pid=1235
```

## 系统要求

- macOS（已在 Sonoma 14.x 上测试）
- Root 权限（`sudo`）
