# 编译与刷机

	面向 leez-p710 的 Batocera 定制固件。本套件提供板级支持与部署脚本。

---

## 1. 编译

* 克隆源码

```bash
git clone https://github.com/batocera-linux/batocera.linux
cd batocera.linux
```

* 同步上游(选项)

```bash
git remote add upstream https://github.com/batocera-linux/batocera.linux
git fetch upstream
git rebase upstream/master
```

* 本地配置

```bash
bash ./local-config.sh
```

* [按照官方文档编译](https://wiki.batocera.org/compile_batocera.linux_from_source)
* 编译产物：

```
output/rk3399/images/batocera/images/leez-p710/batocera-rk3399-leez-p710-<版本>-<日期>.img.gz
```

---

## 2. 刷机

* 工具

```bash
sudo apt install rkdeveloptool # 安装 rkdeveloptool
```

* MiniLoader

```bash
git clone https://github.com/rockchip-linux/rkbin.git
cd rkbin
./tools/boot_merger RKBOOT/RK3399MINIALL.ini # 编译产物: rk3399_loader_v1.30.130.bin
```

* 完整固件(清除数据)

```bash
gzip -dc batocera-rk3399-leez-p710-<版本>-<日期>.img.gz > batocera-leez-p710.img
```

* 升级固件(保留数据)

```bash
gzip -dc batocera-rk3399-leez-p710-<版本>-<日期>.img.gz | head -c 4311744512 > upgrade-batocera-leez-p710.img
```

* 刷写

1. 进入 Maskdown 或者 Loader(本固件不支持),Maskdown 需刷入 MiniLoader

```bash
rkdeveloptool boot rk3399_loader_v1.30.130.bin     # 下载 loader（DDR 初始化）
```

2. 刷入固件

```bash
rkdeveloptool wl 0 batocera-leez-p710.img          # 完整固件
或者
rkdeveloptool wl 0 upgrade-batocera-leez-p710.img  # 升级固件
```

3. 重启

```
rkdeveloptool reboot
```
