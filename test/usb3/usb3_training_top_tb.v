`timescale 1ns/1ps

module usb3_training_top_tb;

	reg reset_n = 1'b0;
	reg phy_pipe_half_clk = 1'b0;
	reg phy_pipe_half_clk_phase = 1'b0;
	reg phy_pipe_quarter_clk = 1'b0;
	wire [31:0] phy_pipe_rx_data;
	wire [3:0] phy_pipe_rx_datak;
	wire [1:0] phy_pipe_rx_valid;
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
	wire [5:0] dbg_pipe_state;
	wire [4:0] dbg_ltssm_state;
	wire [1:0] phy_status_from_model;
	wire partner_rx_elecidle;
	wire [7:0] partner_lfps_bursts;
	integer cycles;
	integer training_com_count = 0;
	integer rx_training_debug_count = 0;
	reg [4:0] previous_ltssm_state = 5'h1f;
	reg tseq_seen = 1'b0;

	always #4 phy_pipe_half_clk = ~phy_pipe_half_clk;

	initial begin
		#2;
		forever #4 phy_pipe_half_clk_phase = ~phy_pipe_half_clk_phase;
	end

	always #8 phy_pipe_quarter_clk = ~phy_pipe_quarter_clk;

	usb3_phy_partner_model phy_model (
		.local_clk(phy_pipe_half_clk),
		.slow_clk(phy_pipe_quarter_clk),
		.reset_n(reset_n),
		.phy_tx_detrx_lpbk(phy_tx_detrx_lpbk),
		.phy_power_down(phy_power_down),
		.dbg_ltssm_state(dbg_ltssm_state),
		.partner_rx_elecidle(partner_rx_elecidle),
		.lfps_burst_count(partner_lfps_bursts),
		.phy_pipe_rx_data(phy_pipe_rx_data),
		.phy_pipe_rx_datak(phy_pipe_rx_datak),
		.phy_pipe_rx_valid(phy_pipe_rx_valid),
		.phy_rx_status(phy_rx_status),
		.phy_phy_status(phy_status_from_model)
	);

	assign phy_rx_elecidle = partner_rx_elecidle;

	always @(posedge phy_pipe_quarter_clk) begin
		if (reset_n && dbg_ltssm_state !== previous_ltssm_state) begin
			$display("LTSSMDBG %0t: ltssm=%0d pipe=%0d tc=%0d tsc=%0d dc=%0d ts1=%b ts2=%b idle_pass=%b",
				$time, dbg_ltssm_state, dbg_pipe_state,
				dut.iu3lt.tc, dut.iu3lt.tsc, dut.iu3lt.dc,
				dut.iu3lt.train_ts1, dut.iu3lt.train_ts2,
				dut.iu3lt.train_idle_pass);
			previous_ltssm_state = dbg_ltssm_state;
		end
	end

	usb3_training_top dut (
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
		.dbg_pipe_state(dbg_pipe_state),
		.dbg_ltssm_state(dbg_ltssm_state)
	);

	always @(posedge phy_pipe_half_clk) begin
		if (reset_n) begin
			if (dbg_ltssm_state == 5'd13 &&
					dut.iu3p.sync_out_active &&
					(^dut.iu3p.sync_out === 1'bx)) begin
				$display("XDBG: raw=%08h/%h valid=%b proc=%08h/%h active=%b align=%0d word_align=%0d sync_a=%08h/%h active=%b sync_b=%08h/%h active=%b sync_out=%08h/%h active=%b power=%b",
					dut.iu3p.pipe_rx_data, dut.iu3p.pipe_rx_datak,
					phy_pipe_rx_valid,
					dut.iu3p.proc_data, dut.iu3p.proc_datak,
					dut.iu3p.proc_active,
					dut.iu3p.align_state, dut.iu3p.word_rx_align,
					dut.iu3p.sync_a, dut.iu3p.sync_ak,
					dut.iu3p.sync_a_active,
					dut.iu3p.sync_b, dut.iu3p.sync_bk,
					dut.iu3p.sync_b_active,
					dut.iu3p.sync_out, dut.iu3p.sync_outk,
					dut.iu3p.sync_out_active,
					phy_power_down);
				$fatal(1, "PIPE marked an unknown aligned word active during Polling.Active");
			end

			if (dbg_ltssm_state == 5'd13 &&
					dut.iu3p.sync_out_active &&
					rx_training_debug_count < 32) begin
				$display("RXDBG %0d: raw=%08h/%h valid=%b proc=%08h/%h active=%b aligned=%08h/%h active=%b tsdet=%0d found=%b%b",
					rx_training_debug_count,
					dut.iu3p.pipe_rx_data, dut.iu3p.pipe_rx_datak,
					phy_pipe_rx_valid,
					dut.iu3p.proc_data, dut.iu3p.proc_datak,
					dut.iu3p.proc_active,
					dut.iu3p.sync_out, dut.iu3p.sync_outk,
					dut.iu3p.sync_out_active,
					dut.iu3p.tsdet_state,
					dut.iu3p.set_ts1_found, dut.iu3p.set_ts2_found);
				rx_training_debug_count = rx_training_debug_count + 1;
			end

			if (dbg_pipe_state == 6'd40 &&
					phy_pipe_tx_data == 32'hC017FFBC &&
					phy_pipe_tx_datak == 4'b0001)
				tseq_seen = 1'b1;

			if ((dbg_ltssm_state == 5'd13 || dbg_ltssm_state == 5'd14) &&
					phy_pipe_tx_data == 32'hBCBCBCBC &&
					phy_pipe_tx_datak == 4'b1111)
				training_com_count = training_com_count + 1;
		end
	end

	initial begin
		#1;
		if (phy_reset_n !== 1'b0 || phy_phy_reset_n !== 1'b0 ||
				phy_out_enable !== 1'b1)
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
			$fatal(1, "PIPE did not reach ST_IDLE after PHY power-on status handshake");
		if (phy_reset_n !== 1'b1 || phy_phy_reset_n !== 1'b1)
			$fatal(1, "PHY reset pins did not deassert with reset_n and power present");
		if (phy_rx_termination !== 1'b1 || phy_rate !== 1'b1)
			$fatal(1, "PIPE did not enable receiver termination and Gen 1 rate");
		$display("PASS: training wrapper reached PIPE ST_IDLE (state %0d)", dbg_pipe_state);

		cycles = 0;
		while (dbg_ltssm_state !== 5'd10 && cycles < 2048) begin
			@(negedge phy_pipe_half_clk);
			cycles = cycles + 1;
		end
		if (dbg_ltssm_state !== 5'd10)
			$fatal(1, "LTSSM did not reach Polling.LFPS after receiver detection");
		$display("PASS: PHY partner completed receiver detection; LTSSM reached Polling.LFPS");

		cycles = 0;
		while (dbg_ltssm_state !== 5'd16 && cycles < 1000000) begin
			@(negedge phy_pipe_half_clk);
			cycles = cycles + 1;
		end
		if (dbg_ltssm_state !== 5'd16 || dbg_pipe_state !== 6'd45)
			$fatal(1, "Link training did not reach LTSSM U0 and PIPE ST_U0 (LTSSM=%0d PIPE=%0d RXDBG=%0d TS1=%b TS2=%b TSDET=%0d)",
				dbg_ltssm_state, dbg_pipe_state, rx_training_debug_count,
				dut.iu3p.ltssm_train_ts1, dut.iu3p.ltssm_train_ts2,
				dut.iu3p.tsdet_state);
		if (!tseq_seen)
			$fatal(1, "PIPE did not transmit the expected TSEQ comma word");
		if (training_com_count < 8)
			$fatal(1, "PIPE did not transmit enough TS ordered-set comma words");
		if (partner_lfps_bursts < 3)
			$fatal(1, "PHY partner did not send enough Polling.LFPS bursts");
		$display("PASS: LTSSM reached U0 and PIPE reached ST_U0 after partner training");
		$display("PASS: observed %0d partner LFPS bursts, PIPE TSEQ, and %0d TS commas",
			partner_lfps_bursts, training_com_count);
		$finish;
	end

	initial begin
		#10000000;
		$fatal(1, "Simulation watchdog expired");
	end

endmodule

module usb3_phy_partner_model (
	input wire local_clk,
	input wire slow_clk,
	input wire reset_n,
	input wire phy_tx_detrx_lpbk,
	input wire [1:0] phy_power_down,
	input wire [4:0] dbg_ltssm_state,
	output reg partner_rx_elecidle,
	output reg [7:0] lfps_burst_count,
	output reg [31:0] phy_pipe_rx_data,
	output reg [3:0] phy_pipe_rx_datak,
	output reg [1:0] phy_pipe_rx_valid,
	output reg [5:0] phy_rx_status,
	output reg [1:0] phy_phy_status
);

	reg [2:0] state;
	reg [3:0] startup_delay;
	reg [1:0] previous_power_down;
	reg [2:0] training_word;
	reg [4:0] idle_training_words;

	always @(posedge local_clk or negedge reset_n) begin
		if (!reset_n) begin
			state <= 3'd0;
			startup_delay <= 4'd0;
			previous_power_down <= 2'b10;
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
					previous_power_down <= phy_power_down;
					state <= 3'd4;
				end
				3'd4: begin
					if (phy_power_down != previous_power_down) begin
						previous_power_down <= phy_power_down;
						phy_phy_status <= 2'b01;
						state <= 3'd5;
					end
				end
				3'd5: begin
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

	always @(negedge local_clk or negedge reset_n) begin
		if (!reset_n) begin
			phy_pipe_rx_data <= 32'b0;
			phy_pipe_rx_datak <= 4'b0;
			phy_pipe_rx_valid <= 2'b0;
			training_word <= 2'd0;
			idle_training_words <= 5'd0;
		end else begin
			case (dbg_ltssm_state)
				5'd13: begin
					phy_pipe_rx_valid <= 2'b11;
					case (training_word)
						3'd0: begin
							phy_pipe_rx_data <= 32'hBCBCBCBC;
							phy_pipe_rx_datak <= 4'b1111;
						end
						3'd1: begin
							phy_pipe_rx_data <= 32'h4A4A0000;
							phy_pipe_rx_datak <= 4'b0000;
						end
						default: begin
							phy_pipe_rx_data <= 32'h4A4A4A4A;
							phy_pipe_rx_datak <= 4'b0000;
						end
					endcase
					training_word <= training_word == 3'd3 ? 3'd0 : training_word + 1'b1;
				end
				5'd14: begin
					phy_pipe_rx_valid <= 2'b11;
					case (training_word)
						3'd0: begin
							phy_pipe_rx_data <= 32'hBCBCBCBC;
							phy_pipe_rx_datak <= 4'b1111;
						end
						3'd1: begin
							phy_pipe_rx_data <= 32'h45450800;
							phy_pipe_rx_datak <= 4'b0000;
						end
						default: begin
							phy_pipe_rx_data <= 32'h45454545;
							phy_pipe_rx_datak <= 4'b0000;
						end
					endcase
					training_word <= training_word == 3'd3 ? 3'd0 : training_word + 1'b1;
				end
				5'd15: begin
					if (idle_training_words < 5'd16) begin
						phy_pipe_rx_valid <= 2'b11;
						case (training_word)
							3'd0: begin
								phy_pipe_rx_data <= 32'hBCBCBCBC;
								phy_pipe_rx_datak <= 4'b1111;
							end
							3'd1: begin
								phy_pipe_rx_data <= 32'h45450800;
								phy_pipe_rx_datak <= 4'b0000;
							end
							default: begin
								phy_pipe_rx_data <= 32'h45454545;
								phy_pipe_rx_datak <= 4'b0000;
							end
						endcase
						training_word <= training_word == 3'd3 ? 3'd0 : training_word + 1'b1;
						idle_training_words <= idle_training_words + 1'b1;
					end else begin
						phy_pipe_rx_data <= 32'b0;
						phy_pipe_rx_datak <= 4'b0;
						phy_pipe_rx_valid <= 2'b00;
					end
				end
				default: begin
					phy_pipe_rx_data <= 32'b0;
					phy_pipe_rx_datak <= 4'b0;
					phy_pipe_rx_valid <= 2'b0;
					training_word <= 2'd0;
					idle_training_words <= 5'd0;
				end
			endcase
		end
	end

	initial begin : send_polling_lfps
		partner_rx_elecidle = 1'bz;
		lfps_burst_count = 8'd0;
		wait (reset_n === 1'b1);
		wait (dbg_ltssm_state === 5'd10);
		while (dbg_ltssm_state === 5'd10) begin
			@(negedge slow_clk);
			if (dbg_ltssm_state !== 5'd10)
				disable send_polling_lfps;
			lfps_burst_count = lfps_burst_count + 1'b1;
			partner_rx_elecidle = 1'b0;
			repeat (62) @(negedge slow_clk);
			partner_rx_elecidle = 1'bz;
			repeat (625) @(negedge slow_clk);
		end
	end

endmodule
