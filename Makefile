RTL_FILES := rtl/axi_pkg.sv rtl/axi4_if.sv rtl/axi4_dma_master.sv
TB_FILES  := vip/axi_seq_item.sv vip/axi_sequencer vip/axi_slave_driver.sv \
			 vip/axi_monitor.sv vip/axi_slave_agent.sv \
			 tb/axi_sva.sv tb/apb_scoreboard.sv tb/axi_coverage.sv \
			 tb/axi_sequences.sv tb/axi_environment.sv tb/axi_test.sv tb/axi_tb_top.sv

.PHONY:	lint bundle clean

lint:
	verilator --lint-only -Wall -Wno-TIMESCALEMOD -Wno-IMPORTSTAR -Wno-UNUSEDSIGNAL -Wno-UNUSEDPARAM -Wno-UNDRIVEN --top-module axi4_dma_master $(RTL_FILES)
bundle:
	mkdir -p build
	cat $(RTL_FILES) > build/design.sv
	cat $(TB_FILES)  > build/testbench.sv
	@echo "[CREATE] - Design.sv & Testbench.sv"

clean:
	rm -rf build
