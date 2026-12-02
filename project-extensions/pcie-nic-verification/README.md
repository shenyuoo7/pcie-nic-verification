# Corundum 网卡完成队列分配与回收验证系统

针对网卡完成队列，构建可交错驱动两个队列的 RTL 测试台，从寄存器配置、入队申请一直核对到槽位回收。检查队满、回绕和反压并发出现时能否正确返回分配结果。

**[查看核心源码 · `tb_cpl_queue.sv`](tb_cpl_queue.sv)**

[tb_cpl_queue.sv](tb_cpl_queue.sv)

## 快速运行

在本仓库根目录运行。环境要求：Icarus Verilog 和 vvp。

```sh
sh run.sh
```

## 验证范围

Icarus 模块仿真中，两队列满时各拒绝一次，释放一个槽位后都能再次入队。全程比对 32 次成功分配，并在累计 62 个反压时钟内确认响应稳定。

[输入格式、接口说明与更多用法](IMPLEMENTATION.md)

## 接口与来源

随仓附有 corundum 的相关设计文件及许可，供本地复现。[文件来源与版本](UPSTREAM.md)
