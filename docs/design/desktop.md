# DSH Go Lite 远程电脑与网关

手机 App 可以通过独立 Agent 主机和 Noise 网关连接电脑上的 DSH、Claude、Codex、agy 等 Agent（[蜂巢](agent-hive.md)）。Lite 已删除 Windows/Linux 桌面原生宿主，本文保留电脑主机、网关、配对与远程连接的协议设计；共享客户端代码仍服务 Android 端。仓库不再提供该中继服务的实现，客户端保留自建中继协议。

## 三块

| 块 | 在哪里 | 管什么 |
|---|---|---|
| 主机 | `runtime/agent-host`（[独立 Agent 主机](agent-host.md)） | 起 Agent、记会话；找到并启动 DSH、网关 |
| 网关 | 主机里的 `lib/gateway/` | 配对、认设备、加密、把连接送到主机和 DSH |
| 客户端 | Android App；电脑/网关共享客户端在 `app/lib/remote/`、`app/lib/desktop/` 与 `packages/dsh_remote/` | 配对、远程电脑、SSH/中继连接；原桌面原生宿主已删除 |

主机作为独立进程运行；Android App 是它的客户端。

## 一种电脑，两种到法

`HostKind.computer` 指一台有主机的电脑，`HostRef.computer(id)`。这台电脑的 id 是 `this`，配对过的电脑用它的公钥指纹。两者的区别只在怎样到达：

- 这台电脑：读 `~/.dsh-go/agents/host.json`，直接连 `127.0.0.1`。没装就从 App 自带的文件装上并启动。
- 配对的电脑：经过网关的加密连接，在本机开一个转发端口。

到达之后走的是同一套 HTTP 和 WebSocket 接口，所以对话、Agent、蜂巢不区分它们。

DSH 是可选的：`GET /dsh-go/v1/dsh` 说它在不在；`POST {"action":"start"}` 找到并启动（`dsh web --host 127.0.0.1 --port 0 --no-open`，已经在跑的就用它），回 `{v:1, installed, version, running, port, token}`；`{"action":"install"}` 装上。没有 DSH 的电脑照样能用其他 Agent。用户自己的 DSH 设置和密钥不改。

## 网关

### 连接

一条可靠的字节流（局域网 TCP、跨网自建零知识盲中继 `dsh-go-relay/1`，或经中继带内协商升级的 WebRTC P2P 数据通道），里面是 `u16` 大端长度加一条 Noise 消息。握手用 `Noise_IK_25519_ChaChaPoly_SHA256`，prologue 是 `dsh-go-gateway/1`：发起方事先知道主机的公钥，双方的长期密钥就是身份，没有账号。普通重连时若同时配置了局域网地址与中继，发起方先给局域网短暂领先窗口再与中继竞速，只允许胜出路径发送激活 ping；一次性配对时严格先试局域网再回落中继，避免双路抢耗配对口令。

握手的两条消息各带一段 JSON：

| 方向 | 内容 |
|---|---|
| 发起 → 主机 | `{v:1, name, platform, pair?, caps?}`，`pair` 是配对口令，`caps` 为可选能力列表（如 `["p2p"]`） |
| 主机 → 发起 | `{v:1, name, id, platform, version, token, caps?, iceServers?}`，或 `{v:1, error}`，然后关闭 |

`error` 是 `unknown`（没配对过或已移除）、`expired`（口令过期或用过）、`version`。`token` 是主机 HTTP 接口的令牌，只在加密连接里给。

发起方握手一完成就发一个 ping；主机收到第一条能解开的传输消息后才把它当作已连上，所以重放录下的握手消息顶不掉在线的连接。

握手之后每条消息是 `u8 类型 + u32 大端流号 + 内容`：

| 类型 | 名字 | 内容 |
|---|---|---|
| 0 | open | `{service}`：`agents`（主机自己的端口）、`dsh`、`hive`、`p2p`（经中继连接时的带内 WebRTC 信令流） |
| 1 | data | 字节 |
| 2 | end | 这一侧写完了 |
| 3 | reset | 出错或不要了，内容是原因 |
| 4 | credit | `u32`，再允许对方在这条流上发这么多字节 |
| 5 / 6 | ping / pong | 流号 0 |

发起方开的流用奇数，主机开的用偶数。每条流起始额度 256 KB，收的一方消化后归还。20 秒没有任何消息就 ping，再过 20 秒没回应就断。一条慢的流不能拖住别的流。

### 配对

主机生成口令，5 分钟有效、只能用一次，二维码和可复制的链接是同一个东西：

`dshgo://pair?v=1&k=<公钥 base64url>&s=<口令 base64url>&n=<名字>&a=<ip:port>,<ip:port>[&r=<中继 URL>]`

`a` 与 `r` 至少存在其一：局域网配对只带 `a`，开启自建中继后附带规范化 `http(s)://` 地址 `r`（纯中继链接可省略 `a`）。扫码的一方先依次试局域网地址，不通再走 `r` 中继，把口令放进握手（若自建中继启用了 `RELAY_TOKEN`，客户端提示输入访问令牌并仅存于本机安全存储）。成功后双方互相记住公钥（以及可选中继地址），以后只认公钥。任何一方都能移除对方，移除后马上断开并清理对应中继令牌。

主机默认不对外监听。第一次打开配对页才开始监听，配对过设备就一直开着；移除最后一台设备就关掉。

环境变量 `DSH_GO_GATEWAY_HOST` 改网关监听的地址（默认所有网卡）。自动化验收和测试设成 `127.0.0.1`：只在本机回环上监听；此时手机连不上，只用于不需要手机的运行。

### 找回来

电脑换了地址时，App 向局域网广播 `{"dshgo":1,"find":"<公钥 sha256 前 16 位 hex>"}`（UDP 47115），认得自己的主机单播回答 `{"dshgo":1,"here":"…","port":n}`。回答只是线索，身份仍由握手确认。拨号出去的电脑连不上时也这样问（子网广播地址和 255.255.255.255），握手成功后才记下新地址。

### 电脑之间

两台电脑配对后直接连一条 `hive` 流（每行一个 JSON 的蜂巢帧，放行规则和经手机时相同：`hive`、`t/…`、`to/…`），手机不在也能一起干活。手机连着两台电脑时可以替它们牵线：向一台要配对链接，交给另一台的 `POST /dsh-go/v1/gateway {"action":"join","link","relayToken?"}`。若对端通过自建中继可达，重连时同样先试局域网与 UDP 发现，失败后自动回落中继。

### 接口

`/dsh-go/v1/gateway`，只给持有主机令牌的一方：

- `GET` → `{v:1, id, name, listening, port, addresses, firewall, relay: {enabled, url, hasToken, status: "off"|"connecting"|"connected"|"error", error}, pairing: {link, expires}|null, devices: [{id, name, platform, kind: "app"|"computer", online, path: "lan"|"p2p"|"relay"|null, lastSeen}]}`（`relay` 永不回传令牌明文）
- `GET ?watch=1` → 同样内容的 SSE，变了就发
- `POST {"action":"pair"}`、`{"action":"cancel"}`、`{"action":"join","link","relayToken?"}`、`{"action":"rename","name"}`、`{"action":"remove","id"}`、`{"action":"firewall"}`、`{"action":"relay","enabled?","url?","token?"}`（`url`/`token` 传 `null` 或空串清空，省略则保持不变）

命令行（`dsh-go-agents`）：

- `dsh-go-agents pair [--relay <url>] [--relay-token <tok>] [--json]` — 生成配对链接（可同时配置中继）
- `dsh-go-agents join <link> [--relay-token <tok>] [--json]` — 加入另一台电脑（支持 `&r=` 中继链接）
- `dsh-go-agents relay status | set <url> [--token <tok>] | on | off [--json]` — 查看或配置自建中继
- `dsh-go-agents devices [--json]` — 列出已配对设备与当前连接路径（`lan` / `relay` / `offline`）

### 经中继带内 P2P 直连升级

当连接通过中继建立且双方在握手 JSON 中均声明 `caps: ["p2p"]` 时，发起方在后台自动发起加密带内 WebRTC 升级，不阻塞中继会话的立即使用：

1. 在既有加密中继会话上打开 `p2p` 流，以按行分隔的 UTF-8 JSON（单行上限 128 KiB，每侧最多 64 条 trickle ICE，默认 15 秒超时）交换 `offer`（附合并后的 `iceServers`，来源依次为中继 `ready`、主机握手回包与默认公共 STUN）、`answer`、`ice` 与出错时的 `abort`。
2. 协商有序二进制 DataChannel **`dsh-gw`**；通道上采用与远程传输一致的 `RTCH` 12 字节大端分片协议（`<= 8 KiB` 透传，`> 8 KiB` 按 8 KiB 切块重组），将其封装为标准网关字节流。
3. `dsh-gw` 打开后，在其上重新执行完整的 `dsh-go-gateway/1` Noise IK 握手并发送激活 `ping`；客户端原子切换活跃会话至 `p2p` 并关闭旧中继会话，主机收到首条可解密传输帧后将路径切换为 `p2p`，上层本地转发端口与 `ComputerLink` 在线状态保持不断。
4. 任一环节失败、对方未声明 `p2p` 或超时（含无 `flutter_webrtc` 的鸿蒙端）均静默回退并关闭临时 Peer，不中断当前中继连接。

### 内置 DSH Remote 账号与同密钥统一路由

独立 Agent 主机内置 ds-harness-remote 支持（`/dsh-go/v1/remote-account` GET/POST 与 `?watch=1` SSE）：

- **同密钥统一身份**：主机默认复用网关的 32 字节 X25519 公钥注册 `role:'host'`（仅在 409 / 吊销时轮换），并注册伴随 `role:'client'`（配对受限模式自动降级为 `hostOnly`）。移动端按 `identityKey` 自动合并同一台电脑的已配对条目与 DSH Remote 列表，不再重复显示。
- **智能路由回落**：已配对电脑优先走网关路径（局域网 → 自建 `dsh-go-relay/1` + 带内 WebRTC P2P）；离线或离开局域网且未配自建中继返回 `unreachable` 时，若同账号下存在同密钥在线 DSH Remote 主机，自动核验相同 32 字节公钥并回落至 DSH Remote（不绕过 `keyChanged` 校验），且无 DSH 引擎时保持 `hasDsh: false`（agents-only 模式正常工作）。
- **多主机并发蜂巢**：客户端 `RemoteAccount` 按主机 ID 维护并发连接池；手机蜂巢可同时接入多台 DSH Remote 主机，桌面「设备」页登录后可一键让同账号下多台其他电脑并发「加入蜂巢 / 断开」。
