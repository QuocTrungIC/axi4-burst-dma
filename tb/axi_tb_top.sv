`ifndef AXI_TB_TOP_SV
`define AXI_TB_TOP_SV
`timescale 1ns/1ps
module axi_tb_top;
	import uvm_pkg::*;
	`include "uvm_macros.svh"
	import axi_tb_pkg::*;
//--------------------------------
	logic ACLK;
//Interface
	axi4_if #(32, 32, 256) axi_vif (ACLK);
//DUT
	axi4_dma_master dut (
		.current_state		(current_state),
		.axi 				(axi_vif.DUT)
	);
//Assertion
	axi_sva u_sva(	
	  //Global
	  	.ACLK				(axi_vif.ACLK),
	  	.ARESETn			(axi_vif.ARESETn),
	  //Control
		.start				(axi_vif.start),
		.cfg_base_addr		(axi_vif.cfg_base_addr),
		.cfg_burst_len		(axi_vif.cfg_burst_len),
	  //Status
		.busy				(axi_vif.busy),
		.done				(axi_vif.done),
	  //Data 	
   		.sram_rd_en			(axi_vif.sram_rd_en	),
   		.sram_rd_addr		(axi_vif.sram_rd_addr),
   		.sram_rd_data		(axi_vif.sram_rd_data),
      //AR Channel
  		.ARVALID			(axi_vif.ARVALID),
    	.ARREADY			(axi_vif.ARREADY),
  		.ARADDR				(axi_vif.ARADDR),
  		.ARLEN				(axi_vif.ARLEN),
  		.ARSIZE				(axi_vif.ARSIZE),
  		.ARBURST			(axi_vif.ARBURST),
	  //R Channel
  		.RREADY 			(axi_vif.RREADY),
  		.RVALID				(axi_vif.RVALID),
  		.RDATA				(axi_vif.RDATA),
  		.RRESP				(axi_vif.RRESP),
  		.RLAST				(axi_vif.RLAST)
	);
//Clock
	initial begin
		ACLK = 1'b0;
		forever #5 ACLK = ~ACLK;
	end
//Reset
	initial begin
		axi_vif.ARESETn = 1'b0;
    	axi_vif.RVALID  = 1'b0;
    	axi_vif.ARREADY = 1'b0;
    	axi_vif.start   = 1'b0;
		#25;
		axi_vif.ARESETn = 1'b1;
	end
//Test
	initial begin
		$dumpfile("dump.vcd");
		$dumpvars(0, axi_tb_top);

		uvm_config_db#(virtual axi4_if)::set(null, "*", "vif", axi_vif);
		run_test("axi_test");
	end
endmodule : axi_tb_top
`endif
