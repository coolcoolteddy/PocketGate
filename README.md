# 口袋网关 PocketGate

按帖子截图还原的原生 iOS 应用。用途是管理 F50 Pro 里的软路由。在家里把设备接上 Wi-Fi 中继后，手机连 F50 Pro 热点即可直接访问，不用再开小火箭。出门用设备流量热点时，访问方式不变。

本机是 Windows，无法编译 iOS 应用。源码按 iOS 26 的 SwiftUI 写完后，需要在装有 Xcode 26 的 Mac 上生成工程并运行。

## 构建

1. 在 Mac 上安装 XcodeGen。本机没有 Mac 时，可以把整个 PocketGate 文件夹拷到 Mac 的 Xcode 里新建工程，再把 Sources 里的文件拖进去。
2. 在终端进入 PocketGate 文件夹，执行 xcodegen generate。
3. 打开 PocketGate.xcodeproj，选一台 iOS 26 模拟器或真机运行。

部署目标写在 project.yml 里，是 iOS 26.0。

## 界面与帖子的对应关系

• 顶部左侧的已连 F50 Pro 菜单：连接状态。点开可以断开或重新连接。
• 顶部右侧的高级功能：进入高级页，里面有软路由开关、地区节点、Wi-Fi 中继、热点与双频、设备状态、指示灯、教程和开源说明。
• 中间设备图：按截图里的白色机身画的示意图。顶部黑条上有 Wi-Fi 图标、信号条和 5G 角标。下面大写 N 是截图里机身中间的标识。
• Wi-Fi 中继 · 自动代理已开：状态标题。开关变化时这行文字跟着变。
• Wi-Fi 青色常亮和信号紫色常亮：机身两颗指示灯的含义，颜色旁边配了文字。
• 0 B/s 实时下行：统计行第一项。打开应用时显示 0，之后每两秒换一个示例值。
• 离线和 5G 信号：统计行第二项。表示设备当前的 5G 信号状态。
• 4 台已连设备：统计行第三项。点开进入已连设备列表，里面是四台示例设备和它们的地址，另有指示灯一节。
• 自动代理，已开启 · 免小火箭：四张功能卡里的第一张。点开后可开关，页面里写了在家和出门两种用法。
• 地区节点，BWG-144-92：四张功能卡里的第二张。点开是节点列表，选中后首页卡片上的名称跟着变。
• Wi-Fi 中继，Xiaomi_小宇：四张功能卡里的第三张。点开填上游 Wi-Fi 名称、密码和频段，保存后弹确认。
• 热点与双频，F50Pro-Open：四张功能卡里的第四张。截图里这一行被截断，只露出热点与双三个字和 F50Pro-Open。此处按双频展开，名称可在真机版本中按固件实际文案改。
• 首页底部、节点标签页和设备标签页：标签栏在 iOS 26 里自动用液态玻璃，滚动时会自动缩小。

## 液态玻璃用法

• 顶部连接菜单用 glassEffect 的胶囊形状。
• 高级功能按钮用 buttonStyle 的 glass 样式。
• 四张功能卡放在 GlassEffectContainer 里，用 glassEffect 的 regular 材质。只有自动代理开启时，第一张卡带一点粉色，强调当前生效的状态。
• 保存设置用 buttonStyle 的 glassProminent。
• 统计行是纯数据区，没有可操作性，用系统 regularMaterial。这样玻璃只落在要点的控件上，符合苹果规范里玻璃属于功能层这一条。
• Reduce Transparency 打开时，四张卡和连接菜单改用 regularMaterial，不再用 glassEffect。

## 数据来源

当前数据是示例值，目的是把界面画全。真实数据接入时替换 AppModel 里这几处。

• 实时下行速度：初始 0 B/s，之后在 0、18 KB/s、64 KB/s、240 KB/s 之间循环。接入后改为向设备接口轮询。
• 地区节点有五项。BWG-144-92 的延迟写成 128 毫秒，其余四项是香港、日本、新加坡和德国节点。
• 已连设备有四台，名称是泛称，地址是 192.168.8.101 到 104。
• 密码框只存在于当前页面，没有写入本地存储。正式版应存入钥匙串。
• 其余开关、节点选择、Wi-Fi 名称和热点名称会存到 UserDefaults，重新打开应用时保留。

## 文件

• Sources/PocketGateApp.swift：应用入口。
• Sources/ContentView.swift：底部的三个标签页。
• Sources/HomeView.swift：首页，含设备示意图、状态行、统计行和功能卡。
• Sources/FeatureViews.swift：自动代理、Wi-Fi 中继、热点与双频三个详情页。
• Sources/RegionNodeListView.swift：地区节点列表。
• Sources/ConnectedDevicesView.swift：已连设备和指示灯。
• Sources/AdvancedView.swift：高级功能、使用教程和开源说明。
• Sources/AppModel.swift：状态、示例节点、示例设备和速度格式化。
• Sources/GlassCard.swift：玻璃修饰的两个小工具，含 Reduce Transparency 的回退。
• project.yml：XcodeGen 的工程定义。

## 已知省略

• 截图里机身右下角有一颗红色小灯，帖子文字没有说明它的含义，应用里没有给它编状态。
• 系统版本显示为等待连接后读取。在真实设备上接入接口后改为实际版本号。
• 教程页按帖子的五句话改写成五步。原帖说教程后续单独出，接入真机后按真实操作重写。

## 打包 IPA

本机是 Windows，没有 Xcode 和 iOS SDK，无法在这里编译出可安装的 IPA。可以二选一。

• 在 Mac 上运行。在终端进入本文件夹，执行 chmod +x scripts/build-ipa.sh 后再执行 ./scripts/build-ipa.sh。脚本依次做生成工程、Release 编译、组装 Payload 和压缩，最后得到 PocketGate.ipa。
• 用 GitHub Actions。把本文件夹推到 GitHub 仓库后，在 Actions 页面手动运行 Build IPA 工作流。工作流在 macos-26 机器上做同样的步骤，完成后产物里有 PocketGate.ipa，下载即可。

两种方式得到的都是未签名 IPA，没有苹果开发者证书时不能直接装到 App Store 上架的流程里。未签名包可用 TrollStore 或 AltStore 安装到已越狱或已侧载的手机上自测。要走 TestFlight 或 App Store，需要开发者账号和签名证书。


## 网页面板（PocketGate Web）

同一套数据也能在浏览器里看：把 `web/` 下的文件丢到路由器的 `/www/pocketgate/` 与 `/www/cgi-bin/`，打开 `http://192.168.11.1/pocketgate/`。

- `web/index.html`：单文件看板，无外部字体与资源。左侧导航（概览/设备/代理），顶部实时状态；流量卡画 120 点面积折线（样本存 sessionStorage，刷新不清空），峰值取整段窗口；系统卡温度/内存/存储/负载；端口卡按 `wanIf` 区分 WAN/LAN 并显示协商速率，网关行可测延迟；无线卡双频 SSID/信道/模式/加密/功率/在线数；设备表按 DHCP 租约列出 IP/MAC/频段/信号（手机端自动收列，可按 IP 或名称过滤）；代理卡按分组列出节点、延迟条排序，点击切换，右上角可触发测速。深/浅色跟随按钮，5s 轮询，页面隐藏时暂停。
- `web/cgi-bin/pocketgate`：sh CGI，读 uci / ubus / iwinfo / proc，返回实时 JSON；`?cfg=1` 只吐 Clash API 地址与 secret（CORS 已放开，浏览器可直接对 9090 调 `PUT /proxies/{group}` 切换节点），`?ping=gw` 走一次 ping，`?clash=1` 返回分组与节点延迟。
- `web/cgi-bin/clash-summary.uc`：ucode 脚本，读 `/tmp/pg-proxies.json`（cron 刷新），适合不想让浏览器直连 9090 的场合。

部署（scp 走 dropbear，需要 `-O`）：

```bash
scp -O web/index.html      root@192.168.11.1:/www/pocketgate/index.html
scp -O web/cgi-bin/pocketgate       root@192.168.11.1:/www/cgi-bin/pocketgate
scp -O web/cgi-bin/clash-summary.uc root@192.168.11.1:/www/cgi-bin/clash-summary.uc
```
