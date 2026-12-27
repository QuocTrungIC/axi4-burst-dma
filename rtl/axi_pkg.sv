`ifndef AXI_PKG_SV
`define AXI_PKG_SV
package axi_pkg;
  //AXI state
	typedef enum bit [1:0] {
		IDLE	= 2'b00,
		SEND_AR	= 2'b01,
		RECV_R	= 2'b10,
		DONE	= 2'b11
	} axi_state_e;
  //ARBURST state
	typedef enum bit [1:0] {
		FIXED	 = 2'b00,
		INCR	 = 2'b01,
		WRAP	 = 2'b10,
		RESERVED = 2'b11
	} arburst_state_e;
  //RRESP state
	typedef enum bit [1:0] {
		OKAY	= 2'b00,
		EXOKAY	= 2'b01,
		SLVERR	= 2'b10,
		DECERR 	= 2'b11
	} rresp_state_e;
endpackage : axi_pkg
`endif
