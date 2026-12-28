`ifndef AXI_IF_SV
`define AXI_IF_SV
interface axi4_if #(
	parameter DATA_WIDTH = 32,
	parameter ADDR_WIDTH = 32,
	parameter SRAM_DEPTH = 256
) (
	input 	logic 					ACLK
);
	logic 							ARESETn;
  //AR channel
  	logic 							ARVALID;
  	logic 							ARREADY;
  	logic [ADDR_WIDTH-1:0] 			ARADDR;
  	logic [7:0] 					ARLEN;
  	logic [2:0] 					ARSIZE;
  	logic [1:0]						ARBURST;
  //R channel
  	logic 							RVALID;
  	logic 							RREADY;
  	logic [DATA_WIDTH-1:0]			RDATA;
  	logic [1:0] 					RRESP;
  	logic 							RLAST;
  //Internal 
   //Control
  	logic							start;
  	logic [ADDR_WIDTH-1:0]			cfg_base_addr;
  	logic [7:0]						cfg_burst_len;
   //Status
   	logic							busy;
   	logic							done;
   //Data
    logic							sram_rd_en;
    logic [$clog2(SRAM_DEPTH)-1:0]	sram_rd_addr;
    logic [DATA_WIDTH-1:0]			sram_rd_data;
`ifndef VERILATOR
//Clocking Block
	clocking cb_drv @(posedge ACLK);
		default input #1step output #1ns;
		output 	ARREADY, 
				RVALID, RDATA, RRESP, RLAST,
				start, cfg_base_addr, cfg_burst_len, sram_rd_en, sram_rd_addr;
				
		input 	ARVALID, ARADDR, ARLEN, ARSIZE, ARBURST,
				RREADY,
				busy, done, sram_rd_data;
	endclocking

	clocking cb_mon @(posedge ACLK);
		default input #1step;
		input 	 ARVALID, ARREADY, ARADDR, ARLEN, ARSIZE, ARBURST,
				 RVALID, RREADY, RDATA, RRESP, RLAST,
				 start, cfg_base_addr, cfg_burst_len, busy, done, sram_rd_en, sram_rd_addr, sram_rd_data;
	endclocking 
//Modport
  //Driver
	modport drv (
		clocking cb_drv,
		input 	 ARESETn
	);
  //Monitor
	modport mon (
		clocking cb_mon,
		input 	 ARESETn
	);
`endif
 //DUT
	modport DUT (
		input 	ACLK, ARESETn, ARREADY, 
				RVALID, RDATA, RRESP, RLAST,
				start, cfg_base_addr, cfg_burst_len, sram_rd_en, sram_rd_addr,
				
		output	ARVALID, ARADDR, ARLEN, ARSIZE, ARBURST,
				RREADY,
				busy, done, sram_rd_data
	);
endinterface : axi4_if
`endif
