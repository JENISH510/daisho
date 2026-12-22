`ifndef USB3_PHY_MONITOR_SV
`define USB3_PHY_MONITOR_SV

class usb3_phy_monitor extends uvm_monitor;

	`uvm_component_utils(usb3_phy_monitor)

	usb3_phy_agent_cfg cfg;
	uvm_analysis_port #(usb3_phy_item) analysis_port;

	function new(string name = "usb3_phy_monitor", uvm_component parent = null);
		super.new(name, parent);
		analysis_port = new("analysis_port", this);
	endfunction

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		if (!uvm_config_db #(usb3_phy_agent_cfg)::get(this, "", "cfg", cfg))
			`uvm_fatal("PHY_CFG", "PHY agent configuration was not supplied")
	endfunction

	task run_phase(uvm_phase phase);
		usb3_phy_item item;
		forever begin
			@(posedge cfg.vif.phy_pipe_half_clk);
			item = usb3_phy_item::type_id::create("item");
			item.phy_pipe_rx_data = cfg.vif.phy_pipe_rx_data;
			item.phy_pipe_rx_datak = cfg.vif.phy_pipe_rx_datak;
			item.phy_pipe_rx_valid = cfg.vif.phy_pipe_rx_valid;
			item.phy_rx_status = cfg.vif.phy_rx_status;
			item.phy_phy_status_i = cfg.vif.phy_phy_status_i;
			item.phy_pwrpresent = cfg.vif.phy_pwrpresent;
			item.phy_rx_elecidle_pull_low = cfg.vif.phy_rx_elecidle_pull_low;
			item.phy_pipe_tx_data = cfg.vif.phy_pipe_tx_data;
			item.phy_pipe_tx_datak = cfg.vif.phy_pipe_tx_datak;
			item.phy_reset_n = cfg.vif.phy_reset_n;
			item.phy_out_enable = cfg.vif.phy_out_enable;
			item.phy_phy_reset_n = cfg.vif.phy_phy_reset_n;
			item.phy_tx_detrx_lpbk = cfg.vif.phy_tx_detrx_lpbk;
			item.phy_tx_elecidle = cfg.vif.phy_tx_elecidle;
			item.phy_rx_elecidle = cfg.vif.phy_rx_elecidle;
			item.phy_power_down = cfg.vif.phy_power_down;
			item.phy_phy_status_o = cfg.vif.phy_phy_status_o;
			item.phy_tx_oneszeros = cfg.vif.phy_tx_oneszeros;
			item.phy_tx_deemph = cfg.vif.phy_tx_deemph;
			item.phy_tx_margin = cfg.vif.phy_tx_margin;
			item.phy_tx_swing = cfg.vif.phy_tx_swing;
			item.phy_rx_polarity = cfg.vif.phy_rx_polarity;
			item.phy_rx_termination = cfg.vif.phy_rx_termination;
			item.phy_rate = cfg.vif.phy_rate;
			item.phy_elas_buf_mode = cfg.vif.phy_elas_buf_mode;
			item.dbg_pipe_state = cfg.vif.dbg_pipe_state;
			item.dbg_ltssm_state = cfg.vif.dbg_ltssm_state;
			analysis_port.write(item);
		end
	endtask

endclass

`endif
