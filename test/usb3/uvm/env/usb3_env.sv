`ifndef USB3_ENV_SV
`define USB3_ENV_SV

class usb3_env extends uvm_env;

	`uvm_component_utils(usb3_env)

	usb3_phy_agent phy_agent_h;

	function new(string name = "usb3_env", uvm_component parent = null);
		super.new(name, parent);
	endfunction

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		phy_agent_h = usb3_phy_agent::type_id::create("phy_agent_h", this);
	endfunction

endclass

`endif
