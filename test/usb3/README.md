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
startup and receiver-detection sequence, then models Polling.LFPS bursts,
TS1/TS2 ordered sets, followed by valid zero-valued PIPE IDLE words for the
final idle phase. It checks the LTSSM reaches U0 and PIPE reaches ST_U0, and
observes representative TSEQ and TS symbols on the DUT's PIPE transmit
outputs. This is a behavioral digital model, not an analog PHY, USB compliance
test, or validation of enumeration or payload data.

The full-top smoke model does not transmit LFPS bursts or TS ordered sets; it
only reaches `Polling.LFPS`. The focused training partner exercises an
idealized digital exchange, but is not a complete USB host or PHY model and
does not validate enumeration, payload transfers, or USB compliance.

With Questa `vsim`/`vlog` available on `PATH`, run from the repository root:

```text
cd test\usb3
vsim -c -do run_questa.do
```

The simulator's `work` library is created in this directory when absent.
