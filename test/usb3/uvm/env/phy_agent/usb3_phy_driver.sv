`ifndef USB3_PHY_DRIVER_SV
`define USB3_PHY_DRIVER_SV

class usb3_phy_driver extends uvm_driver #(usb3_phy_item);

	`uvm_component_utils(usb3_phy_driver)

	usb3_phy_agent_cfg cfg;

	function new(string name = "usb3_phy_driver", uvm_component parent = null);
		super.new(name, parent);
	endfunction

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		if (!uvm_config_db #(usb3_phy_agent_cfg)::get(this, "", "cfg", cfg))
			`uvm_fatal("PHY_CFG", "PHY agent configuration was not supplied")
	endfunction

	task drive_idle();
		cfg.vif.phy_pipe_rx_data = '0;
		cfg.vif.phy_pipe_rx_datak = '0;
		cfg.vif.phy_pipe_rx_valid = '0;
		cfg.vif.phy_rx_status = '0;
		cfg.vif.phy_phy_status_i = '0;
		cfg.vif.phy_pwrpresent = 1'b1;
		cfg.vif.phy_rx_elecidle_pull_low = 1'b0;
	endtask

	task drive_item(usb3_phy_item item);
		@(negedge cfg.vif.phy_pipe_half_clk);
		cfg.vif.phy_pipe_rx_data = item.phy_pipe_rx_data;
		cfg.vif.phy_pipe_rx_datak = item.phy_pipe_rx_datak;
		cfg.vif.phy_pipe_rx_valid = item.phy_pipe_rx_valid;
		cfg.vif.phy_rx_status = item.phy_rx_status;
		cfg.vif.phy_phy_status_i = item.phy_phy_status_i;
		cfg.vif.phy_pwrpresent = item.phy_pwrpresent;
		cfg.vif.phy_rx_elecidle_pull_low = item.phy_rx_elecidle_pull_low;
	endtask

	task run_phase(uvm_phase phase);
		drive_idle();
		forever begin
			seq_item_port.get_next_item(req);
			drive_item(req);
			seq_item_port.item_done();
		end
	endtask

endclass

`endif
