`ifndef AXI_ENVIRONMENT_SV
`define AXI_ENVIRONMENT_SV
class axi_environment extends uvm_environment;
	`uvm_component_utils(axi_environment)

	axi_agent		agent;
	axi_scoreboard 	scb;
	axi_coverage	cg;
//Constructor
	function new (string name = "axi_environment", uvm_component parent = null);
		super.new(name, parent);
	endfunction : new
//Build
	virtual function void build_phase (uvm_phase phase);
		super.build_phase(phase);
		agent = axi_agent::type_id::create("agent", this);
		scb	  = axi_scoreboard::type_id::create("scb", this);
		cg	  = axi_coverage::type_id::create("cg", this);
	endfunction : build_phase
//Connect
	virtual function void connect_phase (uvm_phase phase);
		super.connect_phase(phase);
		agent.ap.connect(scb.fifo.analysis_export);
		agent.ap.connect(cov.analysis_export);
	endfunction : connect_phase	
endclass : axi_environment
`endif
