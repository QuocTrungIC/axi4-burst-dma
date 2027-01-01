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
	axi4_if #(32, 32, 256) axi4_dma_master (ACLK);
//DUT
	axi4_dma_master dut (
		.axi 	(axi4_dma_master.DUT)
	);
//Assertion
	axi_sva u_sva(
	  //Global
	  	.ACLK				(axi4_dma_master.ACLK)
	  	.ARESETn			(axi4_dma_master.ARESETn)
	  //Control
		.start				(axi4_dma_master.start)
		.cfg_base_addr		(axi4_dma_master.cfg_base_add)
		.cfg_burst_len		(axi4_dma_master.cfg_burst_len)
	  //Status
		.busy				(axi4_dma_master.busy)
		.done				(axi4_dma_master.done)
	  //Data 	
   		.sram_rd_en			(axi4_dma_master.sram_rd_en	)
   		.sram_rd_addr		(axi4_dma_master.sram_rd_addr)
   		.sram_rd_data		(axi4_dma_master.sram_rd_data)
      //AR Channel
  		.ARVALID			(axi4_dma_master.ARVALID)
    	.ARREADY			(axi4_dma_master.ARREADY)
  		.ARADDR				(axi4_dma_master.ARADDR)
  		.ARLEN				(axi4_dma_master.ARLEN)
  		.ARSIZE				(axi4_dma_master.ARSIZE)
  		.ARBURST			(axi4_dma_master.ARBURST)
	  //R Channel
  		.RREADY 			(axi4_dma_master.RREADY)
  		.RVALID				(axi4_dma_master.RVALID)
  		.RDATA				(axi4_dma_master.RDATA)
  		.RRESP				(axi4_dma_master.RRESP)
  		.RLAST				(axi4_dma_master.RLAST)
	);
//Clock
	initial begin
		ACLK = 1'b0;
		forever #5 ACLK = ~ACLK;
	end
//Reset
	initial begin
		axi4_dma_master.ARESETn = 1'b0;
		#25;
		axi4_dma_master.ARESETn = 1'b1;
//Test
	initial begin
		$dumpfile("dump.vcd");
		$dumpvars(0, tb_top);

		uvm_config_db#(virtual axi4_if)::set(this, "", "vif", axi4_dma_master);
		run_test("axi_test");
	end
endmodule : axi_tb_top
`endif
