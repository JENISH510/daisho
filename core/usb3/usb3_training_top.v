//
// USB 3.0 link-training top level.
//
// This wrapper retains the PIPE and LTSSM blocks while omitting the link,
// protocol, and endpoint layers. Link-layer transmit inputs are held idle.
//
module usb3_training_top (

input	wire			reset_n,
input	wire			phy_pipe_half_clk,
input	wire			phy_pipe_half_clk_phase,
input	wire			phy_pipe_quarter_clk,

input	wire	[31:0]	phy_pipe_rx_data,
input	wire	[3:0]	phy_pipe_rx_datak,
input	wire	[1:0]	phy_pipe_rx_valid,
output	wire	[31:0]	phy_pipe_tx_data,
output	wire	[3:0]	phy_pipe_tx_datak,

output	wire			phy_reset_n,
output	wire			phy_out_enable,
output	wire			phy_phy_reset_n,
output	wire			phy_tx_detrx_lpbk,
output	wire			phy_tx_elecidle,
inout	wire			phy_rx_elecidle,
input	wire	[5:0]	phy_rx_status,
output	wire	[1:0]	phy_power_down,
input	wire	[1:0]	phy_phy_status_i,
output	wire			phy_phy_status_o,
input	wire			phy_pwrpresent,

output	wire			phy_tx_oneszeros,
output	wire	[1:0]	phy_tx_deemph,
output	wire	[2:0]	phy_tx_margin,
output	wire			phy_tx_swing,
output	wire			phy_rx_polarity,
output	wire			phy_rx_termination,
output	wire			phy_rate,
output	wire			phy_elas_buf_mode,

output	wire	[5:0]	dbg_pipe_state,
output	wire	[4:0]	dbg_ltssm_state
);

	reg				reset_1, reset_2;
	wire			local_reset = reset_n & phy_pwrpresent;
	wire	[1:0]	mux_tx_margin;

	parameter		XTAL_SEL	= 1'b0;
	parameter		PIPE_16BIT	= 1'b0;
	parameter [2:0]	SSC_DIS		= 3'b011;

	always @(posedge phy_pipe_half_clk) begin
		{reset_2, reset_1} <= {reset_1, local_reset};
	end

	assign phy_reset_n = reset_n;
	assign phy_phy_reset_n = reset_n & phy_pwrpresent;
	assign phy_out_enable = 1'b1;

	assign phy_rx_elecidle = reset_2 ? 1'bz : XTAL_SEL;
	assign phy_tx_margin = reset_2 ? mux_tx_margin : SSC_DIS;
	assign phy_phy_status_o = reset_2 ? 1'bz : PIPE_16BIT;

	wire		ltssm_reset_n;
	wire	[4:0]	ltssm_state;
	wire		port_rx_term;
	wire		port_tx_detrx_lpbk;
	wire		port_tx_elecidle;
	wire	[1:0]	port_power_down;
	wire		port_power_go;
	wire		port_power_ack;
	wire		port_power_err;
	wire		ltssm_hot_reset;
	wire		ltssm_training;
	wire		ltssm_train_rxeq;
	wire		ltssm_train_rxeq_pass;
	wire		ltssm_train_active;
	wire		ltssm_train_ts1;
	wire		ltssm_train_ts2;
	wire		ltssm_train_config;
	wire		ltssm_train_idle;
	wire		ltssm_train_idle_pass;
	wire		partner_detect;
	wire		partner_looking;
	wire		partner_detected;
	wire		lfps_recv_active;
	wire		lfps_recv_poll_u1;
	wire		lfps_recv_ping;
	wire		lfps_recv_reset;
	wire		lfps_recv_u2lb;
	wire		lfps_recv_u3;
	wire		ltssm_warm_reset;
	wire	[31:0]	link_in_data;
	wire	[3:0]	link_in_datak;
	wire		link_in_active;
	wire		link_out_stall;

	usb3_pipe iu3p (
		.slow_clk			( phy_pipe_quarter_clk ),
		.local_clk			( phy_pipe_half_clk ),
		.local_clk_capture		( phy_pipe_half_clk_phase ),
		.reset_n			( reset_2 ),
		.ltssm_reset_n			( ltssm_reset_n ),

		.phy_pipe_rx_data		( phy_pipe_rx_data ),
		.phy_pipe_rx_datak		( phy_pipe_rx_datak ),
		.phy_pipe_rx_valid		( phy_pipe_rx_valid ),
		.phy_pipe_tx_data		( phy_pipe_tx_data ),
		.phy_pipe_tx_datak		( phy_pipe_tx_datak ),

		.phy_tx_detrx_lpbk		( phy_tx_detrx_lpbk ),
		.phy_tx_elecidle		( phy_tx_elecidle ),
		.phy_rx_elecidle		( phy_rx_elecidle ),
		.phy_rx_status			( phy_rx_status ),
		.phy_power_down			( phy_power_down ),
		.phy_phy_status			( phy_phy_status_i ),
		.phy_pwrpresent			( phy_pwrpresent ),

		.phy_tx_oneszeros		( phy_tx_oneszeros ),
		.phy_tx_deemph			( phy_tx_deemph ),
		.phy_tx_margin			( mux_tx_margin ),
		.phy_tx_swing			( phy_tx_swing ),
		.phy_rx_polarity		( phy_rx_polarity ),
		.phy_rx_termination		( phy_rx_termination ),
		.phy_rate			( phy_rate ),
		.phy_elas_buf_mode		( phy_elas_buf_mode ),

		.link_in_data			( link_in_data ),
		.link_in_datak			( link_in_datak ),
		.link_in_active			( link_in_active ),
		.link_out_data			( 32'b0 ),
		.link_out_datak			( 4'b0 ),
		.link_out_active		( 1'b0 ),
		.link_out_skp_inhibit		( 1'b0 ),
		.link_out_skp_defer		( 1'b0 ),
		.link_out_stall			( link_out_stall ),

		.partner_detect			( partner_detect ),
		.partner_looking		( partner_looking ),
		.partner_detected		( partner_detected ),

		.ltssm_tx_detrx_lpbk		( port_tx_detrx_lpbk ),
		.ltssm_tx_elecidle		( port_tx_elecidle ),
		.ltssm_power_down		( port_power_down ),
		.ltssm_power_go			( port_power_go ),
		.ltssm_power_ack		( port_power_ack ),
		.ltssm_power_err		( port_power_err ),
		.ltssm_hot_reset		( ltssm_hot_reset ),

		.ltssm_state			( ltssm_state ),
		.ltssm_training			( ltssm_training ),
		.ltssm_train_rxeq		( ltssm_train_rxeq ),
		.ltssm_train_rxeq_pass		( ltssm_train_rxeq_pass ),
		.ltssm_train_active		( ltssm_train_active ),
		.ltssm_train_ts1		( ltssm_train_ts1 ),
		.ltssm_train_ts2		( ltssm_train_ts2 ),
		.ltssm_train_config		( ltssm_train_config ),
		.ltssm_train_idle		( ltssm_train_idle ),
		.ltssm_train_idle_pass		( ltssm_train_idle_pass ),

		.lfps_recv_active		( lfps_recv_active ),
		.lfps_recv_poll_u1		( lfps_recv_poll_u1 ),
		.lfps_recv_ping			( lfps_recv_ping ),
		.lfps_recv_reset		( lfps_recv_reset ),
		.lfps_recv_u2lb			( lfps_recv_u2lb ),
		.lfps_recv_u3			( lfps_recv_u3 ),
		.dbg_state			( dbg_pipe_state )
	);

	usb3_ltssm iu3lt (
		.slow_clk			( phy_pipe_quarter_clk ),
		.local_clk			( phy_pipe_half_clk ),
		.reset_n			( ltssm_reset_n ),
		.vbus_present			( phy_pwrpresent ),
		.port_rx_valid			( |phy_pipe_rx_valid ),
		.port_rx_elecidle		( phy_rx_elecidle ),
		.port_power_state		( phy_power_down ),
		.port_rx_term			( port_rx_term ),
		.port_tx_detrx_lpbk		( port_tx_detrx_lpbk ),
		.port_tx_elecidle		( port_tx_elecidle ),
		.ltssm_state			( ltssm_state ),

		.partner_looking		( partner_looking ),
		.partner_detected		( partner_detected ),
		.partner_detect			( partner_detect ),

		.port_power_ack			( port_power_ack ),
		.port_power_err			( port_power_err ),
		.port_power_down		( port_power_down ),
		.port_power_go			( port_power_go ),

		.training			( ltssm_training ),
		.train_rxeq			( ltssm_train_rxeq ),
		.train_rxeq_pass		( ltssm_train_rxeq_pass ),
		.train_active			( ltssm_train_active ),
		.train_ts1			( ltssm_train_ts1 ),
		.train_ts2			( ltssm_train_ts2 ),
		.train_config			( ltssm_train_config ),
		.train_idle			( ltssm_train_idle ),
		.train_idle_pass		( ltssm_train_idle_pass ),

		.hot_reset			( ltssm_hot_reset ),
		.go_disabled			( 1'b0 ),
		.go_recovery			( 1'b0 ),
		.go_u				( 3'b0 ),

		.lfps_send_ack			( ),
		.lfps_send_poll			( 1'b0 ),
		.lfps_send_ping			( 1'b0 ),
		.lfps_send_u1			( 1'b0 ),
		.lfps_send_u2lb			( 1'b0 ),
		.lfps_send_u3			( 1'b0 ),

		.lfps_recv_active		( lfps_recv_active ),
		.lfps_recv_poll_u1		( lfps_recv_poll_u1 ),
		.lfps_recv_ping			( lfps_recv_ping ),
		.lfps_recv_reset		( lfps_recv_reset ),
		.lfps_recv_u2lb			( lfps_recv_u2lb ),
		.lfps_recv_u3			( lfps_recv_u3 ),
		.warm_reset			( ltssm_warm_reset ),
		.dbg_state			( dbg_ltssm_state )
	);

endmodule
