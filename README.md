# Corundum PCIe 多队列网卡系统级验证

网卡团队要确认多队列同时收发时，每一帧都回到正确的主机缓冲区。队列回绕和下游暂停最容易暴露帧与完成项错配。

[代码、样例和运行方式](portfolio/README.md)

原工程 https://github.com/corundum/corundum ，对应提交为 `1ca0151b97af85aa5dd306d74b6bcec65904d2ce`。
需要原工程接口的用例，请检出此版本，将本仓库的 portfolio 目录放在其根目录，再按项目说明运行。
