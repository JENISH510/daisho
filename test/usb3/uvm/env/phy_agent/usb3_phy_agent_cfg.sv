`ifndef USB3_PHY_AGENT_CFG_SV
`define USB3_PHY_AGENT_CFG_SV

class usb3_phy_agent_cfg extends uvm_object;

	virtual usb3_phy_if vif;
	uvm_active_passive_enum is_active = UVM_ACTIVE;

	`uvm_object_utils_begin(usb3_phy_agent_cfg)
		`uvm_field_enum(uvm_active_passive_enum, is_active, UVM_ALL_ON)
	`uvm_object_utils_end

	function new(string name = "usb3_phy_agent_cfg");
		super.new(name);
	endfunction

endclass

`endif
