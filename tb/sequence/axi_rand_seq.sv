`ifndef AXI_RAND_SEQ_SV
`define AXI_RAND_SEQ_SV
class axi_rand_seq extends axi_sequence;
	`uvm_object_utils(axi_rand_seq)
//Constructor
	function new (string name = "axi_rand_seq");
		super.new(name);
	endfunction : new
//Task
	virtual task body();
	  //Random
		for (int i = 0; i < 200; i++) begin
			req = axi_seq_item::type_id::create($sformatf("rand_normal_%0d", i));
			start_item(req);
			if (!req.randomize() with {
				ar_wait_cycles		== 0;
				r_wait_cycles		== 0;
			}) `uvm_fatal(get_type_name(), "[AXI RAND SEQ] - Can't Randomize")
			finishh_item(item);
		end
	  //Stall Random
	  	for (int i = 0; i < 50; i++) begin
	  		req = axi_seq_item::type_id::create($sformatf("rand_stall_%0d", i));
	  		start_item(req);
			if (!req.randomize())
	  			`uvm_fatal(get_type_name(), "[AXI_RAND_SEQ] - Stall Randomize Failed!")
	  		finish_item(req);
	  	end
	endtask : body
endclass : axi_rand_seq
`endif
