# Corundum 网卡完成队列分配与回收验证系统

针对网卡完成队列，构建可交错驱动两个队列的 RTL 测试台，从寄存器配置、入队申请一直核对到槽位回收。检查队满、回绕和反压并发出现时能否正确返回分配结果。

## 系统源码

系统采用 [corundum](https://github.com/corundum/corundum/tree/1ca0151b97af85aa5dd306d74b6bcec65904d2ce) 的源码快照，点击下列目录或文件即可查看实现。

- [网卡板级工程](fpga/mqnic)
- [网卡逻辑与仿真](fpga/common)
- [Linux驱动](modules)
- [设备管理程序](utils)

[原工程构建与运行说明](README.upstream.md)

## 本仓库扩展

**[查看核心源码 · `tb_cpl_queue.sv`](project-extensions/pcie-nic-verification/tb_cpl_queue.sv)**

[扩展说明、输入样例及运行步骤](project-extensions/pcie-nic-verification/README.md)。运行其中命令前，将当前目录切换到 `project-extensions/pcie-nic-verification`。

原工程的 GitHub Actions 配置保存在 `.github/upstream-workflows/`，可在本地查阅。

