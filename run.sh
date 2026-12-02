#!/bin/sh
set -eu
here=$(CDPATH='' cd -- "$(dirname "$0")" && pwd)
root=$(CDPATH='' cd -- "$here/vendor/corundum" && pwd)
build=$(mktemp -d)
trap 'rm -f "$build/test.vvp"; rmdir "$build"' EXIT
iverilog -g2012 -s tb_cpl_queue -o "$build/test.vvp" \
    "$root/fpga/common/rtl/cpl_queue_manager.v" "$here/tb_cpl_queue.sv"
vvp "$build/test.vvp"
