`ifndef AXI_DRIVER_SV
`define AXI_DRIVER_SV
class axi_driver extends uvm_driver #(axi_seq_item);
	`uvm_component_utils(axi_driver)

	virtual axi4_if 	vif;
//Constructor
	function new (string name = "axi_driver", uvm_component parent = null);
		super.new(name, parent);
	endfunction : new
//Build
	virtual function void build_phase (uvm_phase phase);
		super.build_phase(phase);
		if (!uvm_config_db#(virtual axi4_if)::get(this, "", "vif", vif))
			`uvm_fatal(get_type_name(), "[DRIVER] - Can't detect the interface")
	endfunction : build_phase
//Run
	virtual task run_phase(uvm_phase phase);
	  //Config
		vif.cb_drv.ARREADY				<= 1'b0;
		vif.cb_drv.RVALID				<= 1'b0;
		vif.cb_drv.RDATA				<= '0;
		vif.cb_drv.RRESP				<= '0;
		vif.cb_drv.RLAST				<= 1'b0;
		vif.cb_drv.start				<= 1'b0;
		vif.cb_drv.cfg_base_addr		<= '0;
		vif.cb_drv.cfg_burst_len		<= '0;
		vif.cb_drv.sram_rd_en			<= 1'b0;
		vif.cb_drv.sram_rd_addr			<= '0;
		wait(vif.ARESETn == 1'b1);
		@(vif.cb_drv);
		
		`uvm_info(get_type_name(), ">>>[DRIVER START]", UVM_LOW)
		forever begin
			seq_item_port.try_next_item(req);
			if (req == null) begin
				vif.cb_drv.ARREADY	<= 1'b0;
				vif.cb_drv.RVALID	<= 1'b0;
				@(vif.cb_drv);
			end else begin
				drive_transfer(req);
				seq_item_port.item_done();
			end
		end
	endtask : run_phase
//Task
	virtual task drive_transfer(axi_seq_item item);
		bit [31:0]	captured_addr;	
		bit [7:0]	captured_len;

	  //IDLE
		vif.cb_drv.cfg_base_addr	<=	item.cfg_base_addr;
		vif.cb_drv.cfg_burst_len	<=	item.cfg_burst_len;
		vif.cb_drv.start			<=  1'b1;
		vif.cb_drv.ARREADY       	<= (item.ar_wait_cycles == 0);							//Prepare for AR channel
		@(vif.cb_drv);
		
	  //SEND_AR
	  	vif.cb_drv.start			<=  1'b0;
	  	while (!vif.cb_drv.ARVALID)		@(vif.cb_drv);										//wait ARVALID										
		captured_addr 				 = 	vif.cb_drv.ARADDR;
		captured_len 				 = 	vif.cb_drv.ARLEN;
		
		if (item.ar_wait_cycles > 0) begin
			repeat (item.ar_wait_cycles - 1) @(vif.cb_drv);
			vif.cb_drv.ARREADY   <= 1'b1;
			@(vif.cb_drv);
		end
		vif.cb_drv.start 			<= (item.inj_start_busy == 1'b1);						//Neg-Law; set start = 1, but DUT must ignore it and mustn't change Address
		vif.cb_drv.ARREADY			<=  1'b0;
			
	  //RECV_R
	  	while (!vif.cb_drv.RREADY)		@(vif.cb_drv);										//wait RREADY
		for (int i = 0; i <= captured_len; i++) begin
			if (item.r_wait_cycles > 0) begin												//Law: mustn't transfer any transactions
				repeat (item.r_wait_cycles - 1)	@(vif.cb_drv);
				vif.cb_drv.RVALID		<= 1'b1;
			end
			vif.cb_drv.RVALID		<=  1'b1;
			vif.cb_drv.RDATA		<= 	(32'hA500_0000 ^ (captured_addr + i*4));			//Stimulus DDR: (captured_addr + i*4): ARBURST = INCR (+4 bytes) and 32'hA500_0000^... (XOR gate - mix bit with 0 -> it will be easily when you see the waveform) 
			vif.cb_drv.RRESP 		<=  (item.inj_rresp_slverr && (i == 0)) ? 2'b10 : 2'b00;		//Neg-Law: test variable inj_rresp_slverr
			vif.cb_drv.start 		<=  (item.inj_start_busy == 1'b1);						//Neg-Law; set start = 1, but DUT must ignore it and mustn't change Address
			vif.cb_drv.RLAST		<= 	(i == captured_len);
				 
			do 
				@(vif.cb_drv);
			while (!vif.cb_drv.RREADY);
		end	
		vif.cb_drv.start			<= 1'b0;		
		vif.cb_drv.RVALID			<= 1'b0;
		vif.cb_drv.RLAST			<= 1'b0;		
		
	  //DONE
		while (!vif.cb_drv.done) 	 	@(vif.cb_drv);
		for (int i = 0; i <= captured_len; i++) begin
			vif.cb_drv.sram_rd_en 	<= 1'b1;
			vif.cb_drv.sram_rd_addr <= i;
			@(vif.cb_drv);
		end
		vif.cb_drv.sram_rd_en 		<= 1'b0;
		@(vif.cb_drv);
	//---------------------------------------------------------
	  	`uvm_info(get_type_name(), $sformatf("[Complete Driver] - Mode: Read | Addr=0x%08h Beat=%0d",
	  											captured_addr,  captured_len), UVM_LOW)
	endtask : drive_transfer
endclass : axi_driver
`endif
