RTL_FILES := rtl/axi_pkg.sv rtl/axi4_if.sv rtl/axi4_dma_master.sv

TB_CLASS_FILES := vip/axi_seq_item.sv vip/axi_sequencer.sv vip/axi_driver.sv \
                  vip/axi_monitor.sv vip/axi_agent.sv \
                  tb/axi_scoreboard.sv tb/axi_coverage.sv \
                  tb/sequence/axi_sequence.sv tb/sequence/axi_pos_seq.sv \
                  tb/sequence/axi_neg_seq.sv tb/sequence/axi_rand_seq.sv \
                  tb/axi_environment.sv tb/axi_test.sv

.PHONY: lint bundle clean

lint:
	verilator --lint-only -Wall -Wno-TIMESCALEMOD -Wno-IMPORTSTAR -Wno-UNUSEDSIGNAL -Wno-UNUSEDPARAM -Wno-UNDRIVEN --top-module axi4_dma_master $(RTL_FILES)

bundle:
	mkdir -p build
	cat $(RTL_FILES) > build/design.sv
	{ \
	  echo 'package axi_tb_pkg;'; \
	  echo '  import uvm_pkg::*;'; \
	  echo '  `include "uvm_macros.svh"'; \
	  echo '  import axi_pkg::*;'; \
	  cat $(TB_CLASS_FILES); \
	  echo 'endpackage : axi_tb_pkg'; \
	  cat tb/axi4_sva.sv tb/axi_tb_top.sv; \
	} > build/testbench.sv
	@echo "Created build/design.sv and build/testbench.sv"

clean:
	rm -rf build
