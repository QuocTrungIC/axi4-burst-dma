`ifndef AXI_COVERAGE_SV
`define AXI_COVERAGE_SV
class axi_coverage extends uvm_subscriber #(axi_seq_item);
	`uvm_component_utils(axi_coverage)

	axi_seq_item	item;
	bit [1:0]		burst_rresp;
//Covergroup
	covergroup axi_cg;
		option.per_instance = 1;
		
		cg_arlen : 		coverpoint item.arlen {
			bins single_b 	= {8'd0};				//1 beat
			bins short_b 	= {[8'd1:8'd7]};		//2 -> 8 beats
			bins medium_b 	= {[8'd8:8'd63]};		//9 -> 63 beats 
			bins long_b 	= {[8'd64:8'd254]};		//64 -> 255 beats
			bins max_b 		= {8'd255};				//256 beats (Full Ram)
		}

		cg_addr_zone : 	coverpoint item.araddr[11:0] {
			bins page_start		= {12'h000};
			bins page_middle	= {[12'h004:12'hEFF]};
			bins page_nearly	= {[12'hF00:12'hFFC]};	//Near 4KB
		}

		cg_ar_wait : 	coverpoint item.ar_wait_cycles {
			bins zero_wait		= {0};
			bins wait_cycles	= {[1 : 10]};
		}

		cg_rresp:		coverpoint burst_rresp {
			bins okay		= {2'b00};
			bins not_okay	= {2'b10, 2'b11};
		}
  //Cross
  		cx_len_wait		: cross cg_arlen, cg_ar_wait;
  		
  		cx_4kb_bound	: cross cg_arlen, cg_addr_zone{
  			ignore_bins over_4kb = (binsof(cg_arlen.long_b) || binsof(cg_arlen.max_b))
  						                       && binsof(cg_addr_zone.page_nearly);
  		}
  	endgroup : axi_cg
//Constructor
	function new (string name = "axi_coverage", uvm_component parent = null);
		super.new(name, parent);
		axi_cg = new();
	endfunction : new
//Sample
	virtual function void write (axi_seq_item t);
		item = t;
		burst_rresp = 2'b00;
		
		foreach (t.rresp[i]) begin
			if (t.rresp[i] != 2'b00) begin
				burst_rresp = t.rresp[i];
				break;
			end
		end
		
		axi_cg.sample();
	endfunction : write
//Report
	virtual function void report_phase (uvm_phase phase);
		super.report_phase(phase);
		`uvm_info(get_type_name(), $sformatf("Functional Coverage: %0.2f%%	", axi_cg.get_inst_coverage()), UVM_LOW)
	endfunction : report_phase
endclass : axi_coverage
`endif
