`ifndef USB3_PHY_SEQUENCER_SV
`define USB3_PHY_SEQUENCER_SV

class usb3_phy_sequencer extends uvm_sequencer #(usb3_phy_item);

	`uvm_component_utils(usb3_phy_sequencer)

	function new(string name = "usb3_phy_sequencer", uvm_component parent = null);
		super.new(name, parent);
	endfunction

endclass

`endif
