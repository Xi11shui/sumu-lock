# sumu-lock

一个 Android 定时锁屏守护脚本：到点自动锁屏，来电／通话中自动跳过，通话结束继续锁。

## 依赖

- Root 或 Shizuku（`input keyevent`、`dumpsys` 需要系统权限）
- Android 自带 `/system/bin/sh`

## 用法

```sh
sh /data/local/tmp/sumu_lock.sh <开始时间戳> <结束时间戳>
```

两个参数都是 Unix 时间戳（秒）：

- `S`：开始锁屏的时间
- `E`：结束锁屏的时间

例如，今晚 23:00 锁到次日 02:00：

```sh
sh /data/local/tmp/sumu_lock.sh $(date -d '23:00' +%s) $(date -d 'tomorrow 02:00' +%s)
```

## 行为

- 到点前睡眠等待，到点进入 `engaged` 状态
- 每 2 秒检查一次：屏幕亮着且无来电时，发送 `keyevent 26` 锁屏
- 检测到来电（`mCallState != 0`）或前台是拨号／通话界面时，跳过不锁
- 到结束时间自动退出

## 日志

写入 `/data/local/tmp/sumu_lock.log`，记录 `armed` / `engaged` / `done` 三个阶段。

## License

[MIT](./LICENSE)
