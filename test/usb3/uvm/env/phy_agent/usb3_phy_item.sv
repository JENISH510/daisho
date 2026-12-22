`ifndef USB3_PHY_ITEM_SV
`define USB3_PHY_ITEM_SV

class usb3_phy_item extends uvm_sequence_item;

	rand bit [31:0] phy_pipe_rx_data;
	rand bit [3:0] phy_pipe_rx_datak;
	rand bit [1:0] phy_pipe_rx_valid;
	rand bit [5:0] phy_rx_status;
	rand bit [1:0] phy_phy_status_i;
	rand bit phy_pwrpresent;
	rand bit phy_rx_elecidle_pull_low;

	bit [31:0] phy_pipe_tx_data;
	bit [3:0] phy_pipe_tx_datak;
	bit phy_reset_n;
	bit phy_out_enable;
	bit phy_phy_reset_n;
	bit phy_tx_detrx_lpbk;
	bit phy_tx_elecidle;
	bit phy_rx_elecidle;
	bit [1:0] phy_power_down;
	bit phy_phy_status_o;
	bit phy_tx_oneszeros;
	bit [1:0] phy_tx_deemph;
	bit [2:0] phy_tx_margin;
	bit phy_tx_swing;
	bit phy_rx_polarity;
	bit phy_rx_termination;
	bit phy_rate;
	bit phy_elas_buf_mode;
	bit [5:0] dbg_pipe_state;
	bit [4:0] dbg_ltssm_state;

	`uvm_object_utils_begin(usb3_phy_item)
		`uvm_field_int(phy_pipe_rx_data, UVM_ALL_ON)
		`uvm_field_int(phy_pipe_rx_datak, UVM_ALL_ON)
		`uvm_field_int(phy_pipe_rx_valid, UVM_ALL_ON)
		`uvm_field_int(phy_rx_status, UVM_ALL_ON)
		`uvm_field_int(phy_phy_status_i, UVM_ALL_ON)
		`uvm_field_int(phy_pwrpresent, UVM_ALL_ON)
		`uvm_field_int(phy_rx_elecidle_pull_low, UVM_ALL_ON)
		`uvm_field_int(phy_pipe_tx_data, UVM_ALL_ON)
		`uvm_field_int(phy_pipe_tx_datak, UVM_ALL_ON)
		`uvm_field_int(phy_reset_n, UVM_ALL_ON)
		`uvm_field_int(phy_out_enable, UVM_ALL_ON)
		`uvm_field_int(phy_phy_reset_n, UVM_ALL_ON)
		`uvm_field_int(phy_tx_detrx_lpbk, UVM_ALL_ON)
		`uvm_field_int(phy_tx_elecidle, UVM_ALL_ON)
		`uvm_field_int(phy_rx_elecidle, UVM_ALL_ON)
		`uvm_field_int(phy_power_down, UVM_ALL_ON)
		`uvm_field_int(phy_phy_status_o, UVM_ALL_ON)
		`uvm_field_int(phy_tx_oneszeros, UVM_ALL_ON)
		`uvm_field_int(phy_tx_deemph, UVM_ALL_ON)
		`uvm_field_int(phy_tx_margin, UVM_ALL_ON)
		`uvm_field_int(phy_tx_swing, UVM_ALL_ON)
		`uvm_field_int(phy_rx_polarity, UVM_ALL_ON)
		`uvm_field_int(phy_rx_termination, UVM_ALL_ON)
		`uvm_field_int(phy_rate, UVM_ALL_ON)
		`uvm_field_int(phy_elas_buf_mode, UVM_ALL_ON)
		`uvm_field_int(dbg_pipe_state, UVM_ALL_ON)
		`uvm_field_int(dbg_ltssm_state, UVM_ALL_ON)
	`uvm_object_utils_end

	function new(string name = "usb3_phy_item");
		super.new(name);
	endfunction

endclass

`endif
