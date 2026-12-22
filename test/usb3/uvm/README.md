# USB3 PHY UVM skeleton

This directory is the first UVM layer for `usb3_training_top`, organized using
the agent/environment/test package pattern from
[`JENISH510/axi_protocol_uvm`](https://github.com/JENISH510/axi_protocol_uvm).
It contains one active PHY agent with a sequencer, transaction-driven driver,
and passive monitor. The monitor publishes sampled interface items; there is
no scoreboard, coverage model, protocol checker, training sequence, or PHY
handshake behavior in this skeleton.

The driver initializes its PHY-to-DUT signals to inactive values and waits for
future sequences to send `usb3_phy_item` transactions. Because it does not
respond to PHY status or receiver-detect requests, this is a UVM structure and
DUT connectivity smoke run only; it is not expected to complete link training.

## Files

- `env/phy_agent/usb3_phy_if.sv`: PHY-side signals between the UVM components
  and `usb3_training_top`.
- `env/phy_agent/usb3_phy_agent_pkg.sv`: PHY transaction, configuration,
  sequencer, driver, monitor, and agent.
- `env/usb3_env_pkg.sv`: environment containing the single PHY agent.
- `test/usb3_test_pkg.sv`: base test that configures the agent and prints UVM
  topology.
- `top/usb3_uvm_tb_top.sv`: clocks, reset, virtual-interface registration, and
  named-port connections to `usb3_training_top`.
- `sim/run_usb3_uvm_questa.do`: Questa compile and run script.

## Run with Questa

From `test/usb3/uvm/sim`:

```text
vsim -c -do run_usb3_uvm_questa.do
```

The simulator must provide UVM (`uvm_pkg` and `uvm_macros.svh`). The test runs
for a short fixed interval and exits without checking DUT behavior.
