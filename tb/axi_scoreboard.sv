`ifndef AXI_SCOREBOARD_SV
`define AXI_SCOREBOARD_SV
class axi_scoreboard extends uvm_scoreboard;
	 `uvm_component_utils(axi_scoreboard)

	uvm_tlm_analysis_fifo #(axi_seq_item) fifo;
//Config
	int total_trans   = 0;
	int match 		  = 0;
	int mismatch 	  = 0;
	
	int total_beats   = 0;
	int rresp_err_cnt = 0;
  //Internal
//Constructor
	function new(string name = "axi_scoreboard", uvm_component parent = null);
		super.new(name, parent);
	endfunction : new
//Build
	virtual function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		fifo = new("fifo", this);
	endfunction
//Run
	virtual task run_phase(uvm_phase phase);
		axi_seq_item item;
		forever begin
			fifo.get(item);
			check_transaction(item);
		end
	endtask : run_phase
//Report
	virtual function void report_phase(uvm_phase phase);
		super.report_phase(phase);
		`uvm_info(get_type_name(), ">>>[SCOREBOARD] - Start", UVM_LOW)
		`uvm_info(get_type_name(), "===== [SCOREBOARD REPORT] =====", UVM_LOW)
		`uvm_info(get_type_name(), $sformatf("Total Bursts      : %0d", total_trans  ), UVM_LOW)
		`uvm_info(get_type_name(), $sformatf("Total Beats       : %0d", total_beats  ), UVM_LOW)
		`uvm_info(get_type_name(), $sformatf("Matched Bursts    : %0d", match        ), UVM_LOW)
		`uvm_info(get_type_name(), $sformatf("Mismatch Errors   : %0d", mismatch     ), UVM_LOW)
		`uvm_info(get_type_name(), $sformatf("RRESP != OKAY     : %0d", rresp_err_cnt), UVM_LOW)
		if (mismatch == 0 && total_trans > 0 && match == total_trans) 
			`uvm_info(get_type_name(), ">>>[SCOREBOARD] - Completed", UVM_LOW)
		else 
			`uvm_error(get_type_name(), ">>>[SCOREBOARD] - Failed")
	endfunction : report_phase
//Check
	virtual function void check_transaction (axi_seq_item item);
		bit [31:0] 	exp_addr;
		bit [7:0]  	exp_len;
		int  		exp_beats;
		bit [2:0]  	exp_ar_size  = 3'b010;
		bit [1:0]  	exp_ar_burst = 2'b01;

		bit [31:0]	exp_data;
		bit			burst_ok 	 = 1'b1;		
	  //Calculate
	  	total_trans++;
	  	exp_addr 	= item.cfg_base_addr;
	  	exp_len   	= item.cfg_burst_len;
		exp_beats 	= int'(item.cfg_burst_len) + 1;
	  //AR channel
	  	if (item.araddr != exp_addr || item.arlen != exp_len 
	  			|| item.arsize != exp_ar_size || item.arburst != exp_ar_burst) begin
	  		burst_ok = 1'b0;
	  		mismatch++;
	  		`uvm_error(get_type_name(), $sformatf(
	  		"[AR MISMATCH] Exp(addr=0x%08h len=%0d size=%0b burst=%0b) | Act(addr=0x%08h len=%0d size=%0b burst=%0b)",
	  							exp_addr, exp_len, exp_ar_size, exp_ar_burst,
	  							item.araddr, item.arlen, item.arsize, item.arburst))
	  	end	
	  //Beat count
	  	 if (item.rdata.size() != exp_beats || item.sram_rd_data.size() != exp_beats) begin
	  	 	burst_ok = 1'b0;
	  	 	mismatch++;
			`uvm_error(get_type_name(), $sformatf(
				"[BEAT COUNT MISMATCH] Exp=%0d | R_q=%0d | SRAM_q=%0d",
				exp_beats, item.rdata.size(), item.sram_rd_data.size()))
		end
	  //R channel
	  	for (int i = 0; i < exp_beats; i++) begin
	  		total_beats++;
	  		exp_data = 32'hA500_0000 ^ (exp_addr + i * 4);

	  		if (i < item.rresp.size() && item.rresp[i] != 2'b00) 		
	  			rresp_err_cnt++;
	  			
	  		if (i < item.rdata.size() && item.rdata[i] !== exp_data) begin
	  			burst_ok = 1'b0;
	  			mismatch++;
	  			`uvm_error(get_type_name(), $sformatf(
	  			"[RDATA MISMATCH] Beat %0d | Exp=0x%08h Act=0x%08h",
	  								i, exp_data, item.rdata[i]))
	  		end

	  		if (i < item.sram_rd_data.size() && item.sram_rd_data[i] !== exp_data) begin
	  			burst_ok = 1'b0;
	  			mismatch++;
	  			`uvm_error(get_type_name(), $sformatf(
	  				"[SRAM MISMATCH] Beat %0d | Exp=0x%08h Act=0x%08h",
	  				i, exp_data, item.sram_rd_data[i]))
	  		end
	  	end
	  if (burst_ok) match++;
	endfunction : check_transaction
endclass : axi_scoreboard
`endif
