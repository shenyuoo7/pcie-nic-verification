# Corundum completion queue regression

This directed test instantiates the upstream `cpl_queue_manager.v` IP in
Icarus Verilog. It configures two four-entry rings using AXI-Lite, starting
near the 16-bit pointer rollover. For each enqueue, the scoreboard checks
the queue ID, response tag, pointer, generation phase, address and event
index. It holds the request response stalled for multiple clock cycles and
checks payload stability. Both queues reject one enqueue when full, then
resume after the consumer pointer advances.

Run `sh portfolio/run.sh` from the clone. This test verifies the
completion queue module. Complete PCIe DMA, concurrent outstanding writes,
Ethernet packet contents and NIC timing are outside the exercised path.
