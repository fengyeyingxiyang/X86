# ImmortalWrt X86 固件（GitHub Actions 云编译）

- 目标：x86_64 generic（BIOS + UEFI，`.img.gz`，rootfs 1GB）
- 源码：immortalwrt/immortalwrt `v25.12.2`（apk 包管理器）
- 内置：frps、ZeroTier、OpenVPN、OpenClash（含 Meta 内核）、PassWall（含 xray / sing-box / hysteria / chinadns-ng 等依赖）
- 界面：LuCI 全中文，默认语言 zh_cn
- LAN 地址：192.168.11.1
- OpenVPN：首次开机自动生成 5 个客户端文件 `/etc/openvpn/clients/client1~5.ovpn`（证书内嵌，UDP 1194，服务端网段 10.8.0.0/24）。连接地址在运行工作流时通过 `ovpn_remote` 填写（或设置仓库变量 `OVPN_REMOTE`）
- PassWall：中国大陆外模式；路由本机与 LAN 主机访问任何国外地址（包括节点服务器自身）的 7001-7009 端口都强制走代理。实现方式：路由器上的 `psw-port-fix` 服务给 PassWall 的 `nftables.sh` 打补丁（节点自身地址仅对 7001-7009 以外的端口直连放行）；在 Web 界面升级 PassWall 把脚本覆盖后，服务会在约 10 秒内自动重新打补丁并重启 PassWall

## 使用

Actions → Build ImmortalWrt X86 → Run workflow（推送配置文件到 main 也会自动触发）。
编译完成后固件在 Releases 和 Artifacts 中。

## 文件

- `.github/workflows/build-immortalwrt-x86.yml`：编译流程
- `x86_64.config`：软件包与镜像选项
- `diy-part2.sh`：修改 LAN 默认 IP
- `files/etc/uci-defaults/zz-custom-settings`：首次开机默认设置（中文、时区、PassWall 端口）

## 注意

- OpenClash 与 PassWall 不要同时启用，二者都会接管透明代理。
- PassWall 的“中国大陆 IP 直连”仍然生效：7001-7009 端口若目的地是国内 IP，按直连处理。
- 补丁匹配的规则行数不是 4 时：编译会报错；路由器上升级 PassWall 后则只写系统日志（`logread | grep psw-port-fix`），说明上游脚本结构变了，需要重新适配。
