interface usb3_phy_if;

	logic phy_pipe_half_clk;
	logic phy_pipe_half_clk_phase;
	logic phy_pipe_quarter_clk;
	logic reset_n;

	logic [31:0] phy_pipe_rx_data;
	logic [3:0] phy_pipe_rx_datak;
	logic [1:0] phy_pipe_rx_valid;
	logic [5:0] phy_rx_status;
	logic [1:0] phy_phy_status_i;
	logic phy_pwrpresent;
	logic phy_rx_elecidle_pull_low;

	tri1 phy_rx_elecidle;
	assign phy_rx_elecidle = phy_rx_elecidle_pull_low ? 1'b0 : 1'bz;

	logic [31:0] phy_pipe_tx_data;
	logic [3:0] phy_pipe_tx_datak;
	logic phy_reset_n;
	logic phy_out_enable;
	logic phy_phy_reset_n;
	logic phy_tx_detrx_lpbk;
	logic phy_tx_elecidle;
	logic [1:0] phy_power_down;
	logic phy_phy_status_o;
	logic phy_tx_oneszeros;
	logic [1:0] phy_tx_deemph;
	logic [2:0] phy_tx_margin;
	logic phy_tx_swing;
	logic phy_rx_polarity;
	logic phy_rx_termination;
	logic phy_rate;
	logic phy_elas_buf_mode;
	logic [5:0] dbg_pipe_state;
	logic [4:0] dbg_ltssm_state;

endinterface
