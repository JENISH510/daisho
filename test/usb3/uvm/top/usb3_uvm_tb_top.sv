`timescale 1ns/1ps

module usb3_uvm_tb_top;

	import uvm_pkg::*;
	`include "uvm_macros.svh"
	import usb3_test_pkg::*;

	usb3_phy_if phy_if();

	initial begin
		phy_if.phy_pipe_half_clk = 1'b0;
		forever #4 phy_if.phy_pipe_half_clk = ~phy_if.phy_pipe_half_clk;
	end

	initial begin
		phy_if.phy_pipe_half_clk_phase = 1'b0;
		#2;
		forever #4 phy_if.phy_pipe_half_clk_phase =
			~phy_if.phy_pipe_half_clk_phase;
	end

	initial begin
		phy_if.phy_pipe_quarter_clk = 1'b0;
		forever #8 phy_if.phy_pipe_quarter_clk =
			~phy_if.phy_pipe_quarter_clk;
	end

	initial begin
		phy_if.reset_n = 1'b0;
		repeat (8) @(posedge phy_if.phy_pipe_half_clk);
		@(negedge phy_if.phy_pipe_half_clk);
		phy_if.reset_n = 1'b1;
	end

	usb3_training_top dut (
		.reset_n(phy_if.reset_n),
		.phy_pipe_half_clk(phy_if.phy_pipe_half_clk),
		.phy_pipe_half_clk_phase(phy_if.phy_pipe_half_clk_phase),
		.phy_pipe_quarter_clk(phy_if.phy_pipe_quarter_clk),
		.phy_pipe_rx_data(phy_if.phy_pipe_rx_data),
		.phy_pipe_rx_datak(phy_if.phy_pipe_rx_datak),
		.phy_pipe_rx_valid(phy_if.phy_pipe_rx_valid),
		.phy_pipe_tx_data(phy_if.phy_pipe_tx_data),
		.phy_pipe_tx_datak(phy_if.phy_pipe_tx_datak),
		.phy_reset_n(phy_if.phy_reset_n),
		.phy_out_enable(phy_if.phy_out_enable),
		.phy_phy_reset_n(phy_if.phy_phy_reset_n),
		.phy_tx_detrx_lpbk(phy_if.phy_tx_detrx_lpbk),
		.phy_tx_elecidle(phy_if.phy_tx_elecidle),
		.phy_rx_elecidle(phy_if.phy_rx_elecidle),
		.phy_rx_status(phy_if.phy_rx_status),
		.phy_power_down(phy_if.phy_power_down),
		.phy_phy_status_i(phy_if.phy_phy_status_i),
		.phy_phy_status_o(phy_if.phy_phy_status_o),
		.phy_pwrpresent(phy_if.phy_pwrpresent),
		.phy_tx_oneszeros(phy_if.phy_tx_oneszeros),
		.phy_tx_deemph(phy_if.phy_tx_deemph),
		.phy_tx_margin(phy_if.phy_tx_margin),
		.phy_tx_swing(phy_if.phy_tx_swing),
		.phy_rx_polarity(phy_if.phy_rx_polarity),
		.phy_rx_termination(phy_if.phy_rx_termination),
		.phy_rate(phy_if.phy_rate),
		.phy_elas_buf_mode(phy_if.phy_elas_buf_mode),
		.dbg_pipe_state(phy_if.dbg_pipe_state),
		.dbg_ltssm_state(phy_if.dbg_ltssm_state)
	);

	initial begin
		uvm_config_db #(virtual usb3_phy_if)::set(null, "*", "vif", phy_if);
		run_test();
	end

endmodule
