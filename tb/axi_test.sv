`ifndef AXI_TEST_SV
`define AXI_TEST_SV
class axi_test extends uvm_test;
	`uvm_component_utils(axi_test)
	
	axi_environment env;
  //----------------------
	axi_sequence	seq;
	axi_pos_seq		pos_seq;
	axi_neg_seq		neg_seq;
	axi_rand_seq	rand_seq;
//Constructor
	function new (string name = "axi_test", uvm_component parent = null);
		super.new(name, parent);
	endfunction : new
//Build
	virtual function void build_phase (uvm_phase phase);
		super.build_phase(phase);
		env = axi_environment::type_id::create("env", this);
	endfunction : build_phase 
//Elaboration
	virtual function void end_of_elaboration_phase (uvm_phase phase);
		super.end_of_elaboration_phase(phase);
		uvm_top.print_topology;
	endfunction : end_of_elaboration_phase
//Run
	virtual task run_phase (uvm_phase phase);
		phase.raise_objection(this);
	  //Sequence
	  	seq 		= axi_sequence::type_id::create("seq");
	  	pos_seq 	= axi_pos_seq::type_id::create("pos_seq");
	  	neg_seq 	= axi_neg_seq::type_id::create("neg_seq");
	  	rand_seq 	= axi_rand_seq::type_id::create("rand_seq"); 
	  //Start
	  	pos_seq.start(env.agent.seqr);
	  	neg_seq.start(env.agent.seqr);
	  	rand_seq.start(env.agent.seqr);
	  //End
	  	phase.phase_done.set_drain_time(this, 50ns);
	  	phase.drop_objection(this);
	endtask : run_phase
endclass : axi_test
`endif
