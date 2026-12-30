`ifndef AXI_AGENT_SV
`define AXI_AGENT_SV
class axi_agent extends uvm_agent;
	`uvm_component_utils(axi_agent)

	virtual axi4_if vif;
	axi_sequencer	seqr;
	axi_driver		drv;
	axi_monitor		mon;
	uvm_analysis_port #(axi_seq_item) ap;
//Constructor
	function new (string name = "axi_agent", uvm_component parent = null);
		super.new(name, parent);
	endfunction : new
//Build
	virtual function void build_phase (uvm_phase phase);
		super.build_phase(phase);
		ap = new("ap", this);
		if (!uvm_config_db#(virtual axi4_if)::get(this, "", "vif", vif))
			`uvm_fatal(get_type_name(), "[AGENT] - Can't detect interface")
	  //-------------------------------------------------------------------------------
		uvm_config_db#(virtual axi4_if)::set(this, "mon", "vif", vif);
		mon = axi_monitor::type_id::create("mon", this);
	  //Active mode
		if (get_is_active() == UVM_ACTIVE) begin
			uvm_config_db#(virtual axi4_if)::set(this, "seqr", "vif", vif);
			seqr = axi_sequencer::type_id::create("seqr", this);
		  	
			uvm_config_db#(virtual axi4_if)::set(this, "drv", "vif", vif);
			drv  = axi_driver::type_id::create("drv", this);
		  //--------------------------------------------------------------------
			`uvm_info(get_type_name(), ">>>[AGENT ACTIVE] | Sequencer + Driver + Monitor", UVM_LOW)
	  //Passive mode
		end else
			`uvm_info(get_type_name(), ">>>[AGENT PASSIVE] |  Monitor", UVM_LOW)
	endfunction : build_phase
//Connect
	virtual function void connect_phase (uvm_phase phase);
		super.connect_phase(phase);
		mon.item_collected_port.connect(this.ap);
	  //Active mode
	  	if (get_is_active() == UVM_ACTIVE) begin
	  		drv.seq_item_port.connect(seqr.seq_item_export);
	  		`uvm_info(get_type_name(), ">>>[AGENT ACTIVE] - Connect successfully", UVM_LOW)
	  	end
	endfunction : connect_phase
endclass : axi_agent
`endif
