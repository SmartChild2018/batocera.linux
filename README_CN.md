# 编译与刷机

	面向 IoT-3399M V3.1 的 Batocera 44 定制固件。本套件提供板级支持、补丁与部署脚本。

---

## 1. 编译

* 克隆源码

```bash
git clone -b 44 https://github.com/batocera-linux/batocera.linux  # Batocera 44（U-Boot:2026.04 Kernel 6.6.27）
cd batocera.linux
```

* 同步上游(选项)

```bash
git remote add upstream https://github.com/batocera-linux/batocera.linux
git fetch upstream
git rebase upstream/44
```

* 本地配置

```bash
bash ./local-config.sh
```

* [按照官方文档编译](https://wiki.batocera.org/compile_batocera.linux_from_source)
* 编译产物：

```
output/rk3399/images/batocera/images/iot-3399m/batocera-rk3399-iot-3399m-44-<日期>.img.gz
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
gzip -dc batocera-rk3399-iot-3399m-44-<日期>.img.gz > batocera-iot-3399m.img
```

* 升级固件(保留数据)

```bash
gzip -dc batocera-rk3399-iot-3399m-44-<日期>.img.gz | head -c 4311744512 > upgrade-batocera-iot-3399m.img
```

* 刷写

1. 进入 Maskdown 或者 Loader(本固件不支持),Maskdown 需刷入 MiniLoader

```bash
rkdeveloptool boot rk3399_loader_v1.30.130.bin     # 下载 loader（DDR 初始化）
```

2. 刷入固件

```bash
rkdeveloptool wl 0 batocera-iot-3399m.img          # 完整固件
或者
rkdeveloptool wl 0 upgrade-batocera-iot-3399m.img  # 升级固件
```

3. 重启

```
rkdeveloptool reboot
```

## 3.注意事项
  这个板子有一个硬件看门狗,10分钟会切电重启(完整固件约 5 分钟,升级固件约 2 分钟),因此在刷机模式请尽快刷机