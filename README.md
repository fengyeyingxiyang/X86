# ImmortalWrt X86 固件（GitHub Actions 云构建）

用**官方 ImageBuilder + 官方软件源**出固件，不从源码编译（几分钟完成）。软件包全部来自官方源，之后可以直接在路由器上用官方源升级插件。

- 目标：x86_64 generic，squashfs，rootfs 1GB。只发布两个镜像：`squashfs-combined-efi`（UEFI 启动）和 `squashfs-combined`（传统 BIOS 启动）
- 版本：ImmortalWrt 25.12.2（apk 包管理器）
- 内置：frpc、ZeroTier、OpenVPN、OpenClash（含 Meta 内核）、PassWall
- 界面：LuCI 全中文，默认语言 zh_cn
- LAN 地址：192.168.11.1（首次开机脚本设置）
- OpenVPN：首次开机自动生成 5 个客户端文件 `/etc/openvpn/clients/client1~5.ovpn`（证书内嵌，TCP 1194，服务端网段 10.8.0.0/24）。连接地址在运行工作流时通过 `ovpn_remote` 填写（或设置仓库变量 `OVPN_REMOTE`）
- 改 OpenVPN 连接地址不用重刷：在路由器上执行 `ovpn-set-remote 新域名或IP [端口]`，会同步更新 5 个客户端文件
- PassWall：中国大陆外模式；路由本机与 LAN 主机访问任何国外地址（包括节点服务器自身）的 7001-7009 端口都强制走代理。路由器上的 `psw-port-fix` 服务给 PassWall 的 `nftables.sh` 打补丁（节点自身地址仅对 7001-7009 以外的端口直连放行）；在 Web 界面升级 PassWall 把脚本覆盖后，服务会在约 10 秒内自动重新打补丁并重启 PassWall

## 使用

Actions → Build ImmortalWrt X86 → Run workflow（仅手动触发，推送代码不会自动构建）。完成后两个镜像在 Releases 中。

## 文件

- `.github/workflows/build-immortalwrt-x86.yml`：构建流程
- `packages-required.txt`：必需软件包（官方源缺失则构建失败）
- `packages-optional.txt`：可选软件包（官方源缺失则自动跳过并给出 warning）
- `scripts/build-image.sh`：调用 ImageBuilder，处理可选包缺失
- `files/etc/uci-defaults/zz-custom-settings`：首次开机默认设置（中文、时区、LAN IP、PassWall 端口）
- `files/etc/uci-defaults/zz-openvpn-setup`：首次开机生成 OpenVPN 证书与 5 个客户端文件
- `files/usr/bin/ovpn-set-remote`：在路由器上批量修改客户端文件里的服务器地址
- `files/usr/bin/psw-port-fix`、`psw-port-fix-watch`、`files/etc/init.d/psw-port-fix`：PassWall 端口补丁及自动恢复

## 注意

- OpenClash 与 PassWall 不要同时启用，二者都会接管透明代理。
- PassWall 的“中国大陆 IP 直连”仍然生效：7001-7009 端口若目的地是国内 IP，按直连处理。
- 补丁不适用于某个 PassWall 版本时：构建会报错；路由器上升级 PassWall 后则只写系统日志（`logread | grep psw-port-fix`），需要重新适配补丁。
