# Corundum 网卡完成队列分配与回收验证系统

针对网卡完成队列，构建可交错驱动两个队列的 RTL 测试台，从寄存器配置、入队申请一直核对到槽位回收。检查队满、回绕和反压并发出现时能否正确返回分配结果。

## 仿真两个完成队列的分配与回收

运行环境为 Icarus Verilog 和 vvp。

```sh
cd project-extensions/pcie-nic-verification
sh run.sh
```

Icarus 模块仿真中，两队列满时各拒绝一次，释放一个槽位后都能再次入队。全程比对 32 次成功分配，并在累计 62 个反压时钟内确认响应稳定。

## 实现与文档

- [查看核心源码 · tb_cpl_queue.sv](project-extensions/pcie-nic-verification/tb_cpl_queue.sv)
- [网卡板级工程](fpga/mqnic) · [网卡逻辑与仿真](fpga/common) · [Linux驱动](modules) · [设备管理程序](utils)
- [接口、输入格式与示例](project-extensions/pcie-nic-verification/IMPLEMENTATION.md) · [Corundum 工程文档](README.upstream.md)
