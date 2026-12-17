`timescale 1ns/1ps

module usb3_top_tb;

	reg ext_clk = 1'b0;
	reg reset_n = 1'b0;
	reg phy_pipe_half_clk = 1'b0;
	reg phy_pipe_half_clk_phase = 1'b0;
	reg phy_pipe_quarter_clk = 1'b0;
	reg [31:0] phy_pipe_rx_data = 32'b0;
	reg [3:0] phy_pipe_rx_datak = 4'b0;
	reg [1:0] phy_pipe_rx_valid = 2'b0;
	tri1 phy_rx_elecidle;
	wire [31:0] phy_pipe_tx_data;
	wire [3:0] phy_pipe_tx_datak;
	wire phy_reset_n;
	wire phy_out_enable;
	wire phy_phy_reset_n;
	wire phy_tx_detrx_lpbk;
	wire phy_tx_elecidle;
	wire [5:0] phy_rx_status;
	wire [1:0] phy_power_down;
	wire [1:0] phy_phy_status_o;
	wire phy_phy_status_out;
	reg phy_pwrpresent = 1'b1;
	wire phy_tx_oneszeros;
	wire [1:0] phy_tx_deemph;
	wire [2:0] phy_tx_margin;
	wire phy_tx_swing;
	wire phy_rx_polarity;
	wire phy_rx_termination;
	wire phy_rate;
	wire phy_elas_buf_mode;
	reg [8:0] buf_in_addr = 9'b0;
	reg [31:0] buf_in_data = 32'b0;
	reg buf_in_wren = 1'b0;
	wire buf_in_request;
	wire buf_in_ready;
	reg buf_in_commit = 1'b0;
	reg [10:0] buf_in_commit_len = 11'b0;
	wire buf_in_commit_ack;
	reg [8:0] buf_out_addr = 9'b0;
	wire [31:0] buf_out_q;
	wire [10:0] buf_out_len;
	wire buf_out_hasdata;
	reg buf_out_arm = 1'b0;
	wire buf_out_arm_ack;
	wire vend_req_act;
	wire [7:0] vend_req_request;
	wire [15:0] vend_req_val;
	wire [5:0] dbg_pipe_state;
	wire [4:0] dbg_ltssm_state;
	wire [1:0] phy_status_from_model;
	integer cycles;

	always #5 ext_clk = ~ext_clk;
	always #4 phy_pipe_half_clk = ~phy_pipe_half_clk;
	initial begin
		#2;
		forever #4 phy_pipe_half_clk_phase = ~phy_pipe_half_clk_phase;
	end
	always #8 phy_pipe_quarter_clk = ~phy_pipe_quarter_clk;

	usb3_phy_partner_model phy_model (
		.local_clk(phy_pipe_half_clk),
		.reset_n(reset_n),
		.phy_tx_detrx_lpbk(phy_tx_detrx_lpbk),
		.phy_rx_status(phy_rx_status),
		.phy_phy_status(phy_status_from_model)
	);

	usb3_top dut (
		.ext_clk(ext_clk),
		.reset_n(reset_n),
		.phy_pipe_half_clk(phy_pipe_half_clk),
		.phy_pipe_half_clk_phase(phy_pipe_half_clk_phase),
		.phy_pipe_quarter_clk(phy_pipe_quarter_clk),
		.phy_pipe_rx_data(phy_pipe_rx_data),
		.phy_pipe_rx_datak(phy_pipe_rx_datak),
		.phy_pipe_rx_valid(phy_pipe_rx_valid),
		.phy_pipe_tx_data(phy_pipe_tx_data),
		.phy_pipe_tx_datak(phy_pipe_tx_datak),
		.phy_reset_n(phy_reset_n),
		.phy_out_enable(phy_out_enable),
		.phy_phy_reset_n(phy_phy_reset_n),
		.phy_tx_detrx_lpbk(phy_tx_detrx_lpbk),
		.phy_tx_elecidle(phy_tx_elecidle),
		.phy_rx_elecidle(phy_rx_elecidle),
		.phy_rx_status(phy_rx_status),
		.phy_power_down(phy_power_down),
		.phy_phy_status_i(phy_status_from_model),
		.phy_phy_status_o(phy_phy_status_out),
		.phy_pwrpresent(phy_pwrpresent),
		.phy_tx_oneszeros(phy_tx_oneszeros),
		.phy_tx_deemph(phy_tx_deemph),
		.phy_tx_margin(phy_tx_margin),
		.phy_tx_swing(phy_tx_swing),
		.phy_rx_polarity(phy_rx_polarity),
		.phy_rx_termination(phy_rx_termination),
		.phy_rate(phy_rate),
		.phy_elas_buf_mode(phy_elas_buf_mode),
		.buf_in_addr(buf_in_addr),
		.buf_in_data(buf_in_data),
		.buf_in_wren(buf_in_wren),
		.buf_in_request(buf_in_request),
		.buf_in_ready(buf_in_ready),
		.buf_in_commit(buf_in_commit),
		.buf_in_commit_len(buf_in_commit_len),
		.buf_in_commit_ack(buf_in_commit_ack),
		.buf_out_addr(buf_out_addr),
		.buf_out_q(buf_out_q),
		.buf_out_len(buf_out_len),
		.buf_out_hasdata(buf_out_hasdata),
		.buf_out_arm(buf_out_arm),
		.buf_out_arm_ack(buf_out_arm_ack),
		.vend_req_act(vend_req_act),
		.vend_req_request(vend_req_request),
		.vend_req_val(vend_req_val),
		.dbg_pipe_state(dbg_pipe_state),
		.dbg_ltssm_state(dbg_ltssm_state)
	);

	initial begin
		#1;
		if (phy_reset_n !== 1'b0 || phy_phy_reset_n !== 1'b0 || phy_out_enable !== 1'b1)
			$fatal(1, "PHY reset/output-enable pins did not reflect the asserted reset");

		repeat (8) @(posedge phy_pipe_half_clk);
		@(negedge phy_pipe_half_clk);
		reset_n = 1'b1;

		cycles = 0;
		while (dbg_pipe_state !== 6'd10 && cycles < 64) begin
			@(negedge phy_pipe_half_clk);
			cycles = cycles + 1;
		end
		if (dbg_pipe_state !== 6'd10)
			$fatal(1, "PIPE did not reach ST_IDLE after the PHY power-on status handshake");
		if (phy_reset_n !== 1'b1 || phy_phy_reset_n !== 1'b1)
			$fatal(1, "PHY reset pins did not deassert with reset_n and power present");
		if (phy_rx_termination !== 1'b1 || phy_rate !== 1'b1)
			$fatal(1, "PIPE did not enable receiver termination and Gen 1 rate");
		$display("PASS: PHY reset/status handshake reached PIPE ST_IDLE (state %0d)", dbg_pipe_state);

		cycles = 0;
		while (dbg_ltssm_state !== 5'd10 && cycles < 2048) begin
			@(negedge phy_pipe_half_clk);
			cycles = cycles + 1;
		end
		if (dbg_ltssm_state !== 5'd10)
			$fatal(1, "LTSSM did not reach Polling.LFPS after simulated receiver detection");
		$display("PASS: PHY partner model completed receiver detection; LTSSM reached Polling.LFPS");
		$display("INFO: The model does not exchange LFPS or training ordered sets; U0 is not tested.");
		$finish;
	end

	initial begin
		#100000;
		$fatal(1, "Simulation watchdog expired");
	end

endmodule

module usb3_phy_partner_model (
	input wire local_clk,
	input wire reset_n,
	input wire phy_tx_detrx_lpbk,
	output reg [5:0] phy_rx_status,
	output reg [1:0] phy_phy_status
);

	reg [2:0] state;
	reg [3:0] startup_delay;

	always @(posedge local_clk or negedge reset_n) begin
		if (!reset_n) begin
			state <= 3'd0;
			startup_delay <= 4'd0;
			phy_rx_status <= 6'b0;
			phy_phy_status <= 2'b0;
		end else begin
			case (state)
				3'd0: begin
					if (startup_delay == 4'd3) begin
						phy_phy_status <= 2'b01;
						state <= 3'd1;
					end else begin
						startup_delay <= startup_delay + 1'b1;
					end
				end
				3'd1: begin
					phy_phy_status <= 2'b0;
					state <= 3'd2;
				end
				3'd2: begin
					if (phy_tx_detrx_lpbk) begin
						phy_rx_status <= 6'b000011;
						phy_phy_status <= 2'b01;
						state <= 3'd3;
					end
				end
				3'd3: begin
					phy_rx_status <= 6'b0;
					phy_phy_status <= 2'b0;
					state <= 3'd4;
				end
				default: begin
					phy_rx_status <= 6'b0;
					phy_phy_status <= 2'b0;
				end
			endcase
		end
	end

endmodule
