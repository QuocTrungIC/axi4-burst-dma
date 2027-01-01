`ifndef AXI_NEG_SEQ_SV
`define AXI_NEG_SEQ_SV
class axi_neg_seq extends axi_sequence;
	`uvm_object_utils(axi_neg_seq)
//Constructor
	function new (string name = "axi_neg_seq");
		super.new(name);
	endfunction : new
//Task
	virtual task body();
	  //Start_Busy
		send_burst(32'h0000_0010, 8'd7, 2, 0, 1'b1, 1'b0);
	  //Response_Error
		send_burst(32'h0000_0010, 8'd7, 0, 0, 1'b0, 1'b1);	  
	endtask : body
endclass : axi_neg_seq
`endif
