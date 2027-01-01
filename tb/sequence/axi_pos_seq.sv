`ifndef AXI_POS_SEQ_SV
`define AXI_POS_SEQ_SV
class axi_pos_seq extends axi_sequence;
	`uvm_object_utils(axi_pos_seq)
//Constructor
	function new (string name = "axi_pos_seq");
		super.new(name);
	endfunction : new
//Task
	virtual task body();
		bit [31:0] target_addr;
		bit [7:0]  b2b_lens[5] = '{8'd0, 8'd3, 8'd15, 8'd64, 8'd255};
		
		for (int i = 0; i < 5; i++) begin
			target_addr = 32'h0000_0010 + (i * 4);
	  	  //Single_01
			send_burst(32'h0000_0000, 8'd0);
			send_burst(32'h0000_0100, 8'd0);
	  	  //Burst_01
			send_burst(32'h0000_0000, 8'd3,   0, 0);
			send_burst(32'h0000_0000, 8'd15,  0, 0);
			send_burst(32'h0000_0000, 8'd64,  0, 0);
			send_burst(32'h0000_0000, 8'd255, 0, 0);
			send_burst(32'h0000_0FFC, 8'd0,   2, 0);
			send_burst(32'h0000_0F00, 8'd15,  2, 0);
	  	  //Burst_02 - Full
	  		send_burst(32'h0000_0200, 8'd255, 0, 0);
	  		send_burst(32'h0000_0200, 8'd255, 2, 1);
	  	  //4KB_Edge
	  		send_burst(32'h0000_0FF0, 8'd3);			//End in 0xFFC (Edge of the Address)
	  	  
		end
		  //Back2Back
		  	for (int i = 0; i < 20; i++) begin
		  		send_burst(32'h0000_0010 + (i * 32'h40), b2b_lens[i % 5], 0, 0);
		  	end  	
	endtask : body
endclass : axi_pos_seq
`endif
