`ifndef AXI_SVA_SV
`define AXI_SVA_SV
module axi_sva #(
	parameter	DATA_WIDTH = 32,
	parameter	ADDR_WIDTH = 32,
	parameter	SRAM_DEPTH = 256
) (
	input logic 							ACLK, ARESETn,
  //Internal
   //Control
	input logic								start,
	input logic	[31:0] 						cfg_base_addr,
	input logic [7:0]  						cfg_burst_len,
   //Status
	input logic 							busy;
	input logic 							done;
   //Data 	
   	input logic 							sram_rd_en;
   	input logic [$clog2(SRAM_DEPTH)-1:0] 	sram_rd_addr,
   	input logic [DATA_WIDTH-1:0] 			sram_rd_data,
  //AR Channel
  	input logic 							ARVALID, ARREADY
  	input logic	[ADDR_WIDTH-1:0] 			ARADDR,
  	input logic [7:0] 						ARLEN,
  	input logic [1:0] 						ARSIZE,
  	input logic [1:0] 						ARBURST,
  //R Channel
  	input logic 							RREADY, RVALID,
  	input logic [DATA_WIDTH-1:0] 			RDATA,
  	input logic [1:0] 						RRESP,
  	input logic 							RLAST	
);
//Property
  //1. Reset
  	property p_rst_ar;
  		@(posedge ACLK) disable iff (!ARESETn);
  			(!ARESETn) |-> (!ARVALID && !ARREADY);
  	endproperty

  	property p_rst_valid;
  		@(posedge ACLK) disable iff (!ARESETn);
  			(ARESETn) |=> (!ARVALID && !RVALID);
  	endproperty
  //2. AR channel
  	property p_ar_hold;
  		@(posedge ACLK) disable iff (!ARESETn);
  			(ARVALID && !ARREADY) |=> (ARVALID);
  	endproperty

  	property p_ar_stable;
  		@(posedge ACLK) disable iff (!ARESETn);
  			(!ARREADY) |-> ($stable(ARADDR) && $stable(ARLEN) && $stable(ARLEN) && $stable(ARBURST)); 
  	endproperty
  //3. R channel
  	property p_r_hold;
  		@(posedge ACLK) disable iff (!ARESETn);
  			(RVALID && !RREADY) |-> (RVALID);
  	endproperty

  	property p_r_stable;
  		@(posedge ACLK) disable iff (!ARESETn);
  			(!RREADY) |-> ($stable(RDATA) && $stable(RRESP) && $stable(RLAST));
  	endproperty
  //4. Function
  	property p_4kb_bound;
  		@(posedge ACLK) disable iff (!ARESETn);
  			(ARBURST == 2'b01 && ARSIZE == 3'b010) |-> ((ARADDR[11:0] + (ARLEN + 1) *4) <= 12'd4096);
  	endproperty

  	property p_burst_cfg;
  		@(posedge ACLK)	disable iff (!ARESETn);
  			(ARBURST == 2'b01 && ARSIZE == 3'b010);
  	endproperty
//Assert
	a_rst_ar: assert property (p_rst_ar);
				else $error("[SVA ERROR] - When ARESETn = 1'b0 | ARVALID & ARREADY rise up");
				
	a_rst_valid: assert property (p_rst_valid);
				else $error("[SVA ERROR] - After ARESETn = 1'b1 | VALID rise up");
				
	a_ar_hold: assert property (p_ar_hold);
				else $error("[SVA ERROR] - When ARVALID = 1'b1 && ARREADY = 1'b0 | ARVALID fall down");
				
	a_ar_stable: assert property (p_ar_stable);
				else $error("[SVA ERROR] - Wait for ARREADY rise up | AR Payload unstable");
				
	a_r_hold: assert property (p_r_hold);
				else $error("[SVA ERROR] - When RVALID = 1'b1 && RREADY = 1'b0 | RVALID fall down");
				
	a_r_stable: assert property (p_r_stable);
				else $error("[SVA ERROR] - Wait for RREADY = 1'b1 | RDATA & RRESP & RLAST unstable");
				
	a_4kb_bound: assert property (p_4kb_bound);
				else $error("[SVA ERROR] - Pass 4KB Bound");
				
	a_burst_cfg: assert property (p_burst_cfg);
				else $error("[SVA ERROR] - ARBURST & ARSIZE change");	
//Cover
	c_rst_exit: cover property(
		@(posedge ACLK) disable iff (!ARESETn);
		($rose(ARESETn));
	);
	
	c_ar_stall: cover property(
		@(posedge ACLK) disable iff (!ARESETn);
			(ARVALID && !ARREADY);
	);
	
	c_r_stall: cover property(
		@(posedge ACLK) disable iff (!ARESETn);
			(RVALID && !RREADY);
	);
	
	c_burst_done: cover property(
		@(posedge ACLK) disable iff (!ARESETn);
			(RVALID && RREADY && RLAST);
	);
endmodule : axi_sva
`endif
