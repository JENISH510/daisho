# USB3 RTL smoke test

This Questa test compiles the complete `core/usb3` RTL closure and instantiates
`usb3_top` directly. The minimal PIPE PHY-partner model acknowledges PHY
power-on readiness and returns a successful receiver-detect status. The
testbench checks PHY reset/configuration, PIPE startup to `ST_IDLE`, and LTSSM
entry into `Polling.LFPS`.

For link-training work, `core/usb3/usb3_training_top.v` provides a smaller
top-level wrapper around `usb3_pipe` and `usb3_ltssm`. It removes the link,
protocol, and endpoint layers, and holds the PIPE link-layer transmit inputs
idle. Its PHY-side ports and `dbg_pipe_state`/`dbg_ltssm_state` outputs are
intended for a PHY partner model or a future UVM agent. The wrapper does not
simulate a host or PHY partner itself.

To compile only the PIPE/LTSSM training path and run its startup smoke test:

```text
cd test\usb3
vsim -c -do run_training_questa.do
```

This focused test uses the same minimal PHY partner behavior as the full-top
smoke test. It checks startup through receiver detection to `Polling.LFPS`;
reaching U0 still requires modeling LFPS and training ordered-set exchanges.

The model does not transmit LFPS bursts or TS ordered sets, and does not model a
USB host/link protocol. Reaching `Polling.LFPS` is not link training; this test
does not demonstrate U0, enumeration, or a functioning host.

With Questa `vsim`/`vlog` available on `PATH`, run from the repository root:

```text
cd test\usb3
vsim -c -do run_questa.do
```

The simulator's `work` library is created in this directory when absent.
