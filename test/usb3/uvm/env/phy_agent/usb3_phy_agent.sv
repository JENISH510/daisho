`ifndef USB3_PHY_AGENT_SV
`define USB3_PHY_AGENT_SV

class usb3_phy_agent extends uvm_agent;

	`uvm_component_utils(usb3_phy_agent)

	usb3_phy_agent_cfg cfg;
	usb3_phy_driver driver_h;
	usb3_phy_monitor monitor_h;
	usb3_phy_sequencer sequencer_h;

	function new(string name = "usb3_phy_agent", uvm_component parent = null);
		super.new(name, parent);
	endfunction

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		if (!uvm_config_db #(usb3_phy_agent_cfg)::get(this, "", "cfg", cfg))
			`uvm_fatal("PHY_CFG", "PHY agent configuration was not supplied")

		uvm_config_db #(usb3_phy_agent_cfg)::set(this, "monitor_h", "cfg", cfg);
		monitor_h = usb3_phy_monitor::type_id::create("monitor_h", this);

		if (cfg.is_active == UVM_ACTIVE) begin
			uvm_config_db #(usb3_phy_agent_cfg)::set(this, "driver_h", "cfg", cfg);
			uvm_config_db #(usb3_phy_agent_cfg)::set(this, "sequencer_h", "cfg", cfg);
			driver_h = usb3_phy_driver::type_id::create("driver_h", this);
			sequencer_h = usb3_phy_sequencer::type_id::create("sequencer_h", this);
		end
	endfunction

	function void connect_phase(uvm_phase phase);
		super.connect_phase(phase);
		if (cfg.is_active == UVM_ACTIVE)
			driver_h.seq_item_port.connect(sequencer_h.seq_item_export);
	endfunction

endclass

`endif
