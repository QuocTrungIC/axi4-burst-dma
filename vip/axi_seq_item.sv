`ifndef AXI_SEQ_ITEM
`define AXI_SEQ_ITEM
class axi_seq_item extends uvm_sequence_item;
	
//Initialization
  //Stimulus
	rand bit [31:0] 	cfg_base_addr;
	rand bit [7:0]  	cfg_burst_len;
	
	rand int unsigned	ar_wait_cycles;
	rand int unsigned	r_wait_cycles;
	rand bit 			inj_start_busy;
	rand bit 			inj_rresp_slverr;
  //Observed
  	bit	[31:0]			araddr;
  	bit [7:0]			arlen;
  	bit [2:0]			arsize;
  	bit [1:0]			arburst;
  	bit [31:0]			rdata[$];
  	bit [1:0]			rresp[$];
  	bit [31:0]			sram_rd_data[$];
//Constraint
  //Range
	constraint addr_range {
		cfg_base_addr < 32'h0001_0000; 		// < 64KB
	}
	constraint wait_cycle_range {
		ar_wait_cycles inside {[0:5]};
		r_wait_cycles inside {[0:5]};
	}
  //Align
	constraint addr_align {
		cfg_base_addr[1:0] == 2'b00;		
	}
  //Cross
	constraint addr_len_cross {
		13'(cfg_base_addr[11:0]) + (13'(cfg_burst_len) + 13'd1) * 13'd4 <= 13'd4096;	
	}	
  //Dist
   	constraint inj_dist {
   		soft inj_start_busy == 1'b0;
   		soft inj_rresp_slverr == 1'b0;
   	}
//Factory
	`uvm_object_utils_begin(axi_seq_item)
		`uvm_field_int				(cfg_base_addr, UVM_ALL_ON | UVM_HEX)
		`uvm_field_int				(cfg_burst_len, UVM_ALL_ON | UVM_HEX)
		`uvm_field_int				(ar_wait_cycles, UVM_ALL_ON | UVM_HEX)
		`uvm_field_int				(r_wait_cycles, UVM_ALL_ON | UVM_HEX)
		`uvm_field_int				(inj_start_busy, UVM_ALL_ON | UVM_HEX)
		`uvm_field_int				(inj_rresp_slverr, UVM_ALL_ON | UVM_HEX)
		
		`uvm_field_int				(araddr, UVM_ALL_ON | UVM_HEX)
		`uvm_field_int				(arlen, UVM_ALL_ON | UVM_HEX)
		`uvm_field_int				(arsize, UVM_ALL_ON | UVM_HEX)
		`uvm_field_int				(arburst, UVM_ALL_ON | UVM_HEX)
		`uvm_field_queue_int		(rdata, UVM_ALL_ON | UVM_HEX)
		`uvm_field_queue_int		(rresp, UVM_ALL_ON | UVM_HEX)
		`uvm_field_queue_int		(sram_rd_data, UVM_ALL_ON | UVM_HEX)
	`uvm_object_utils_end
//Construction
	function new (string name = "axi_seq_item");
		super.new(name);
	endfunction : new
endclass : axi_seq_item
`endif
