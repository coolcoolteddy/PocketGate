# ImmortalWrt / OpenWrt 安装

页面本身就是一个静态文件（`web/index.html`），三种装法按需要选。

## 1. 直接装 ipk（opkg，ImmortalWrt 23.05 及更早）

```
scp pocketgate-web_1.0.0_all.ipk root@192.168.1.1:/tmp/
ssh root@192.168.1.1
opkg install /tmp/pocketgate-web_1.0.0_all.ipk
```

装好后浏览器打开 `http://192.168.1.1/pocketgate/`。
卸载：`opkg remove pocketgate-web`。

## 2. ImmortalWrt 24.10+（apk）

24.10 起默认包管理器换成 apk，ipk 装不上，要用 SDK 编 apk：

```
cp -r openwrt/pocketgate-web package/
make package/pocketgate-web/compile V=s
# 产物：bin/packages/*/base/pocketgate-web_1.0.0-1_all.apk
```

装：

```
apk add --allow-untrusted pocketgate-web_1.0.0-1_all.apk
```

## 2b. 预生成的 apk（未签名，直接装）

仓库里 `scripts/build-apk.mjs` 可以不用 SDK 直接生成 noarch 的 apk v2 包（apk-tools 3 能读）：

```
node scripts/build-apk.mjs      # -> build-out/pocketgate-web_1.0.0-r0_noarch.apk
```

装的时候必须带 `--allow-untrusted`（包没签名）：

```
scp build-out/pocketgate-web_1.0.0-r0_noarch.apk root@192.168.1.1:/tmp/
ssh root@192.168.1.1 "apk add --allow-untrusted /tmp/pocketgate-web_1.0.0-r0_noarch.apk"
```

卸：`apk del pocketgate-web`。若 apk 报格式错误，就走 SDK 编译（见上）或直接把 index.html 拷到 /www/pocketgate/。

## 3. 不打包，直接拷

```
ssh root@192.168.1.1 "mkdir -p /www/pocketgate"
scp web/index.html root@192.168.1.1:/www/pocketgate/index.html
```

## 本地生成 ipk（不用 SDK）

```
node scripts/build-ipk.mjs
```

产物在 `build-out/pocketgate-web_1.0.0_all.ipk`。包是 noarch，只含静态文件，
所以不需要交叉编译。`node scripts/verify-ipk.mjs <文件>` 可以打印包内清单核对。

## 4. 做成自己的软件源（能在 LuCI「软件包」里看到）

在路由器上找个目录放包，比如 `/mnt/usb/repo`，把 ipk 拷进去，然后：

```
cd /mnt/usb/repo
opkg-make-index .        # 没这个命令就先 opkg update && opkg install opkg-utils
echo "src/gz pocketgate file:///mnt/usb/repo" >> /etc/opkg/customfeeds.conf
opkg update
opkg install pocketgate-web
```

之后 LuCI → 系统 → 软件包 里搜 pocketgate 就能装。
（24.10 的 apk 需要 `apk mkpkg --info ...` 生成索引，换行改成 `/etc/apk/repositories.d/` 里加一行即可。）
