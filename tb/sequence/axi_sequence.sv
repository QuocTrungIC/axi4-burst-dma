`ifndef AXI_SEQUENCE_SV
`define AXI_SEQUENCE_SV
class axi_sequence extends uvm_sequence #(axi_seq_item);
	`uvm_object_utils(axi_sequence)
//Constructor
	function new (string name = "axi_sequence");
		super.new(name);
	endfunction : new
//Task
	virtual task send_burst (
		bit [31:0] 	addr, 
		bit [7:0] 	len, 
		int 		ar_wait 	= 0, 
		int 		r_wait 		= 0, 
		bit 		inj_busy 	= 1'b0, 
		bit 		inj_err 	= 1'b0
		);
		req = axi_seq_item::type_id::create("req");
		start_item(req);
		if (!req.randomize() with {
			cfg_base_addr 		== addr;
			cfg_burst_len		== len;
			ar_wait_cycles		== ar_wait;
			r_wait_cycles		== r_wait;
			inj_start_busy		== inj_busy;
			inj_rresp_slverr	== inj_err;
		}) `uvm_fatal(get_type_name(), "[AXI Sequence] - Can't Randomize")
		finish_item(req);
	endtask : send_burst
endclass : axi_sequence
`endif
