`ifndef USB3_BASE_TEST_SV
`define USB3_BASE_TEST_SV

class usb3_base_test extends uvm_test;

	`uvm_component_utils(usb3_base_test)

	usb3_env env_h;
	usb3_phy_agent_cfg phy_agent_cfg_h;
	virtual usb3_phy_if vif;

	function new(string name = "usb3_base_test", uvm_component parent = null);
		super.new(name, parent);
	endfunction

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		if (!uvm_config_db #(virtual usb3_phy_if)::get(this, "", "vif", vif))
			`uvm_fatal("PHY_VIF", "PHY virtual interface was not supplied by the testbench top")

		phy_agent_cfg_h = usb3_phy_agent_cfg::type_id::create("phy_agent_cfg_h");
		phy_agent_cfg_h.vif = vif;
		phy_agent_cfg_h.is_active = UVM_ACTIVE;
		uvm_config_db #(usb3_phy_agent_cfg)::set(
			this, "env_h.phy_agent_h", "cfg", phy_agent_cfg_h);

		env_h = usb3_env::type_id::create("env_h", this);
	endfunction

	function void end_of_elaboration_phase(uvm_phase phase);
		super.end_of_elaboration_phase(phase);
		uvm_top.print_topology();
	endfunction

	task run_phase(uvm_phase phase);
		phase.raise_objection(this);
		#200ns;
		phase.drop_objection(this);
	endtask

endclass

`endif
