`ifndef USB3_PHY_AGENT_PKG_SV
`define USB3_PHY_AGENT_PKG_SV

`include "usb3_phy_if.sv"

package usb3_phy_agent_pkg;

	import uvm_pkg::*;
	`include "uvm_macros.svh"

	`include "usb3_phy_item.sv"
	`include "usb3_phy_agent_cfg.sv"
	`include "usb3_phy_sequencer.sv"
	`include "usb3_phy_driver.sv"
	`include "usb3_phy_monitor.sv"
	`include "usb3_phy_agent.sv"

endpackage

`endif
