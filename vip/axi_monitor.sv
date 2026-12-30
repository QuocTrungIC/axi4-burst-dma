`ifndef AXI_MONITOR_SV
`define AXI_MONITOR_SV
class axi_monitor extends uvm_monitor;
	`uvm_component_utils(axi_monitor)

	virtual axi4_if 	vif;
	uvm_analysis_port #(axi_seq_item) item_collected_port;
	int item_collected = 0;
//Constructor
	function new (string name = "axi_monitor", uvm_component parent = null);
		super.new(name, parent);
	endfunction : new
//Build
	virtual function void build_phase (uvm_phase phase);
		super.build_phase(phase);
		item_collected_port = new("item_collected_port", this);
		if (!uvm_config_db#(virtual axi4_if)::get(this, "", "vif", vif))	
			`uvm_fatal(get_type_name(), "[MONITOR] - Can't detect the interface")
	endfunction : build_phase
//Run
	virtual task run_phase(uvm_phase phase);
		axi_seq_item	item;
		wait (vif.ARESETn);
		@(vif.cb_mon);
		`uvm_info(get_type_name(), ">>>[MONITOR] - Start", UVM_LOW)
	  //----------------------------------------------------------
	  	forever begin
	  		@(vif.cb_mon);
	  	  //IDLE
			while (!(vif.cb_mon.start && !vif.cb_mon.busy))		@(vif.cb_mon);
				item = axi_seq_item::type_id::create("item");
				item.ar_wait_cycles = 0;
				item_collected++;
				item.cfg_base_addr		=  vif.cb_mon.cfg_base_addr;
				item.cfg_burst_len		=  vif.cb_mon.cfg_burst_len;
	  	  //SEND_AR
			while (!(vif.cb_mon.ARVALID && vif.cb_mon.ARREADY))  begin
				if (vif.cb_mon.ARVALID && !vif.cb_mon.ARREADY)
					item.ar_wait_cycles++;
				@(vif.cb_mon);
			end	
				item.araddr				=	vif.cb_mon.ARADDR;
				item.arlen				=	vif.cb_mon.ARLEN;
				item.arsize				=	vif.cb_mon.ARSIZE;
				item.arburst			=	vif.cb_mon.ARBURST;
				
				`uvm_info(get_type_name(), $sformatf("		[AR Channel] | ARADDR=0x%08h ARLEN=%0d ARSIZE=%0h ARBURST=%0b", 
																item.araddr, item.arlen, item.arsize, item.arburst), UVM_LOW)

			
	  	  //RECV_R
	  	  	do 
	  	  		begin	@(vif.cb_mon);
	  	  		if (vif.cb_mon.RVALID && vif.cb_mon.RREADY)	begin
					item.rdata.push_back(vif.cb_mon.RDATA);
					item.rresp.push_back(vif.cb_mon.RRESP);
				end
			end while (!(vif.cb_mon.RVALID && vif.cb_mon.RREADY && vif.cb_mon.RLAST));
			
	  	  //DONE	  	  
			while (!vif.cb_mon.sram_rd_en) 	@(vif.cb_mon);
			for (int i = 0; i <= item.arlen; i++) begin
				@(vif.cb_mon); 
				item.sram_rd_data.push_back(vif.cb_mon.sram_rd_data);
	  	    end	
	  	  	`uvm_info(get_type_name(), $sformatf(">>>[MONITOR COLLECTED %02d]", item_collected), UVM_LOW)
  		  //Broadcast
  		  	item_collected_port.write(item);  	  														  	  													
		end	  	
	endtask : run_phase
endclass : axi_monitor
`endif
