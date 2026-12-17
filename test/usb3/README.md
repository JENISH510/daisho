# USB3 RTL smoke test

This Questa test compiles the complete `core/usb3` RTL closure and instantiates
`usb3_top` directly. The minimal PIPE PHY-partner model acknowledges PHY
power-on readiness and returns a successful receiver-detect status. The
testbench checks PHY reset/configuration, PIPE startup to `ST_IDLE`, and LTSSM
entry into `Polling.LFPS`.

The model does not transmit LFPS bursts or TS ordered sets, and does not model a
USB host/link protocol. Reaching `Polling.LFPS` is not link training; this test
does not demonstrate U0, enumeration, or a functioning host.

With Questa `vsim`/`vlog` available on `PATH`, run from the repository root:

```text
cd test\usb3
vsim -c -do run_questa.do
```

The simulator's `work` library is created in this directory when absent.
