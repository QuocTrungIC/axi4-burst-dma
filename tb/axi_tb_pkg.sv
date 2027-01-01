`ifndef AXI_TB_PKG_SV
`define AXI_TB_PKG_SV
package axi_tb_pkg;
	import uvm_pkg::*;
	`include "uvm_macros.svh"
	import axi_pkg::*;
	
	`include "axi_seq_item.sv"
	`include "axi_sequencer.sv"
	`include "axi_driver.sv"
	`include "axi_monitor.sv"
	`include "axi_agent.sv"
	`include "axi_scoreboard.sv"

	`include "axi_sequence.sv"
	`include "axi_pos_seq.sv"
	`include "axi_neg_seq.sv"
	`include "axi_rand_seq.sv"

	`include "axi_coverage.sv"
	
	`include "axi_environment.sv"
	`include "axi_test.sv"
endpackage : axi_tb_pkg
`endif
