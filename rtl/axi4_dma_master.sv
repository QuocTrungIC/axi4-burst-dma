`ifndef AXI4_DMA_MASTER_SV
`define AXI4_DMA_MASTER_SV

`timescale 1ns/1ps
import axi_pkg::*;

module axi4_dma_master #(
	parameter DATA_WIDTH = 32,
	parameter ADDR_WIDTH = 32,
	parameter SRAM_DEPTH = 256
) (
	axi4_if.DUT 	axi,
  //State
    output axi_state_e			current_state		//FSM
);
	logic [DATA_WIDTH-1:0] 			sram_buf [0:SRAM_DEPTH-1];
	axi_state_e						next_state;
	
	logic [$clog2(SRAM_DEPTH)-1:0] 	beat_cnt;
//--------------------------------------------------------------
//Command
  //In this vers, I lock the ARBUST and ARSIZE 
	assign axi.ARBURST   = 2'b01;			
	assign axi.ARSIZE	 = 3'b010; 		//4 bytes
//FSM
  	always_comb begin
		next_state = current_state;
		case (current_state)
			IDLE:	 if (axi.start) 							next_state = SEND_AR;						
			SEND_AR: if (axi.ARVALID && axi.ARREADY) 			next_state = RECV_R;						
			RECV_R:	 if (axi.RVALID && axi.RREADY && axi.RLAST) next_state = DONE;
			DONE: 	  											next_state = IDLE;						
			default: 											next_state = IDLE;
		endcase
	end
	always_ff @(posedge axi.ACLK or negedge axi.ARESETn) begin
		if (!axi.ARESETn) begin
			axi.busy		<= 1'b0;
			axi.done 		<= 1'b0;
			axi.ARVALID 	<= 1'b0;
			axi.RREADY	 	<= 1'b0;
			current_state 	<= IDLE;
		end else begin
			current_state 	<= next_state;
			axi.ARVALID   	<= (next_state == SEND_AR);
			axi.RREADY    	<= (next_state == RECV_R);
			axi.busy      	<= (next_state != IDLE);
			axi.done      	<= (next_state == DONE);
		end
	end
//Datapath
	always_ff @(posedge axi.ACLK or negedge axi.ARESETn) begin
		if (!axi.ARESETn) begin 
			beat_cnt <= '0;
			axi.ARADDR <= '0;
			axi.ARLEN <= '0;
		end else begin
			if (current_state == IDLE && axi.start) begin
				axi.ARADDR 	<= axi.cfg_base_addr;
				axi.ARLEN  	<= axi.cfg_burst_len;
				beat_cnt	<= '0;
				//To synchorus the SEND_AR state, I code it in IDLE
			end else if (current_state == RECV_R) begin
				if (axi.RVALID && axi.RREADY) begin			//current_state == RECV_R is working on DDR so it's slow, so to confirm that I check again
					sram_buf[beat_cnt] 	<= axi.RDATA;
					beat_cnt 			<= beat_cnt + 1;
				end
			end
		end
	end
//Transfer data
	always_ff @(posedge axi.ACLK or negedge axi.ARESETn) begin
		if (!axi.ARESETn) 
			axi.sram_rd_data	<= '0;
		else if (axi.sram_rd_en) 
			axi.sram_rd_data <= sram_buf[axi.sram_rd_addr];
	end
 endmodule : axi4_dma_master
 `endif
