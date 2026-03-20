# ============================================================
# Makefile — UART UVM Verification
# Tool    : ModelSim/Questa (Windows Git Bash)
# Chạy từ : thư mục gốc project (cùng cấp với Makefile)
# ============================================================
#
# CẤU TRÚC THƯ MỤC (PHẢI ĐÚNG Y CHANG):
#
#   UVM_UART_Verification/      ← chạy make ở đây
#   ├── Makefile
#   ├── rtl/
#   │   ├── uart_tx.sv
#   │   └── uart_rx.sv
#   ├── verif/
#   │   ├── env/                ← uart_pkg.sv + tất cả .svh env
#   │   │   ├── uart_pkg.sv
#   │   │   ├── uart_agent_config.svh
#   │   │   ├── uart_sequencer.svh
#   │   │   ├── uart_driver.svh
#   │   │   ├── uart_input_monitor.svh
#   │   │   ├── uart_output_monitor.svh
#   │   │   ├── uart_coverage.svh
#   │   │   ├── uart_scoreboard.svh
#   │   │   ├── uart_agent.svh
#   │   │   └── uart_env.svh
#   │   ├── seq/
#   │   │   ├── uart_seq_item.svh
#   │   │   └── uart_sequence.svh
#   │   ├── tb/
#   │   │   ├── uart_interface.sv
#   │   │   └── tb_top.sv
#   │   └── test/
#   │       └── uart_test.svh
#   └── sim/                    ← để trống, Makefile tự tạo work/
#
# ============================================================
# CÁCH DÙNG:
#   make compile
#   make simulate
#   make simulate TEST=uart_tx_write_test SEED=42
#   make regression_day1
#   make regression_day2
#   make regression_day3
#   make regression_day4
#   make regression_day5
#   make coverage_report
#   make coverage_html
#   make reproduce TEST=uart_random_test SEED=4007
#   make clean
# ============================================================

TEST ?= uart_random_test
SEED ?= 0

# Paths
RTL_DIR   = rtl
VERIF_DIR = verif
SIM_DIR   = sim

# +incdir: 4 thư mục để vlog tìm .svh files
INCDIR = +incdir+../$(VERIF_DIR)/env \
         +incdir+../$(VERIF_DIR)/seq \
         +incdir+../$(VERIF_DIR)/test \
         +incdir+../$(VERIF_DIR)/tb

# ============================================================
# Compile
# ============================================================
compile:
	cd $(SIM_DIR) && vlib work
	cd $(SIM_DIR) && vmap work work
	cd $(SIM_DIR) && vlog -sv ../$(RTL_DIR)/uart_tx.sv
	cd $(SIM_DIR) && vlog -sv ../$(RTL_DIR)/uart_rx.sv
	cd $(SIM_DIR) && vlog -sv $(INCDIR) ../$(VERIF_DIR)/env/uart_pkg.sv
	cd $(SIM_DIR) && vlog -sv $(INCDIR) \
	    ../$(VERIF_DIR)/tb/uart_interface.sv \
	    ../$(VERIF_DIR)/tb/tb_top.sv
	@echo === Compile OK ===

# ============================================================
# Simulate
# ============================================================
simulate:
	cd $(SIM_DIR) && vopt work.tb_top -o top_optimized +acc +cover=sbfec
	@echo set NoQuitOnFinish 1                                > $(SIM_DIR)/current_run.do
	@echo onbreak {resume}                                   >> $(SIM_DIR)/current_run.do
	@echo run -all                                           >> $(SIM_DIR)/current_run.do
	@echo coverage save $(TEST)_seed$(SEED).ucdb             >> $(SIM_DIR)/current_run.do
	@echo quit                                               >> $(SIM_DIR)/current_run.do
	cd $(SIM_DIR) && vsim -c top_optimized \
	    +UVM_TESTNAME=$(TEST) \
	    +ntb_random_seed=$(SEED) \
	    -coverage \
	    -do "do current_run.do"
	@echo === Done: sim/$(TEST)_seed$(SEED).ucdb ===

reproduce:
	@echo === REPRODUCING: TEST=$(TEST) SEED=$(SEED) ===
	$(MAKE) simulate TEST=$(TEST) SEED=$(SEED)

# ============================================================
# NGÀY 1 — Sanity Tests
# ============================================================
regression_day1:
	@echo ======== DAY 1 - SANITY ========
	$(MAKE) simulate TEST=uart_tx_write_test    SEED=1001
	$(MAKE) simulate TEST=uart_rx_read_test     SEED=1002
	$(MAKE) simulate TEST=uart_boundary_test    SEED=1003
	$(MAKE) simulate TEST=uart_alternating_test SEED=1004
	@echo === Day 1 done ===

# ============================================================
# NGÀY 2 — Constrained Random
# ============================================================
regression_day2:
	@echo ======== DAY 2 - RANDOM ========
	$(MAKE) simulate TEST=uart_random_test    SEED=2001
	$(MAKE) simulate TEST=uart_random_test    SEED=2002
	$(MAKE) simulate TEST=uart_random_test    SEED=2003
	$(MAKE) simulate TEST=uart_random_test    SEED=2004
	$(MAKE) simulate TEST=uart_random_test    SEED=2005
	$(MAKE) simulate TEST=uart_stress_test    SEED=2101
	$(MAKE) simulate TEST=uart_stress_test    SEED=2102
	$(MAKE) simulate TEST=uart_stress_test    SEED=2103
	$(MAKE) simulate TEST=uart_all_bytes_test SEED=2201
	$(MAKE) simulate TEST=uart_all_bytes_test SEED=2202
	@echo === Day 2 done ===

# ============================================================
# NGÀY 3 — Coverage Closure
# ============================================================
regression_day3:
	@echo ======== DAY 3 - COVERAGE CLOSURE ========
	$(MAKE) simulate TEST=uart_full_coverage_test SEED=3001
	$(MAKE) simulate TEST=uart_full_coverage_test SEED=3002
	$(MAKE) simulate TEST=uart_full_coverage_test SEED=3003
	$(MAKE) simulate TEST=uart_full_coverage_test SEED=3004
	$(MAKE) simulate TEST=uart_full_coverage_test SEED=3005
	$(MAKE) simulate TEST=uart_back2back_test     SEED=3101
	$(MAKE) simulate TEST=uart_back2back_test     SEED=3102
	$(MAKE) simulate TEST=uart_back2back_test     SEED=3103
	$(MAKE) simulate TEST=uart_data_pattern_test  SEED=3201
	$(MAKE) simulate TEST=uart_data_pattern_test  SEED=3202
	$(MAKE) coverage_report
	@echo === Day 3 done — check sim/coverage_report.txt ===

# ============================================================
# NGÀY 4 — Full Regression
# ============================================================
regression_day4:
	@echo ======== DAY 4 - FULL REGRESSION ========
	$(MAKE) simulate TEST=uart_random_test        SEED=4001
	$(MAKE) simulate TEST=uart_random_test        SEED=4002
	$(MAKE) simulate TEST=uart_random_test        SEED=4003
	$(MAKE) simulate TEST=uart_random_test        SEED=4004
	$(MAKE) simulate TEST=uart_random_test        SEED=4005
	$(MAKE) simulate TEST=uart_random_test        SEED=4006
	$(MAKE) simulate TEST=uart_random_test        SEED=4007
	$(MAKE) simulate TEST=uart_random_test        SEED=4008
	$(MAKE) simulate TEST=uart_random_test        SEED=4009
	$(MAKE) simulate TEST=uart_random_test        SEED=4010
	$(MAKE) simulate TEST=uart_stress_test        SEED=4101
	$(MAKE) simulate TEST=uart_stress_test        SEED=4102
	$(MAKE) simulate TEST=uart_stress_test        SEED=4103
	$(MAKE) simulate TEST=uart_stress_test        SEED=4104
	$(MAKE) simulate TEST=uart_stress_test        SEED=4105
	$(MAKE) simulate TEST=uart_full_coverage_test SEED=4201
	$(MAKE) simulate TEST=uart_full_coverage_test SEED=4202
	$(MAKE) simulate TEST=uart_full_coverage_test SEED=4203
	$(MAKE) simulate TEST=uart_full_coverage_test SEED=4204
	$(MAKE) simulate TEST=uart_full_coverage_test SEED=4205
	$(MAKE) simulate TEST=uart_back2back_test     SEED=4301
	$(MAKE) simulate TEST=uart_back2back_test     SEED=4302
	$(MAKE) simulate TEST=uart_back2back_test     SEED=4303
	$(MAKE) simulate TEST=uart_all_bytes_test     SEED=4401
	$(MAKE) simulate TEST=uart_all_bytes_test     SEED=4402
	$(MAKE) coverage_report
	@echo === Day 4 done ===

# ============================================================
# NGÀY 5 — Sign-off
# ============================================================
regression_day5:
	@echo ======== DAY 5 - SIGN-OFF ========
	$(MAKE) simulate TEST=uart_random_test        SEED=5001
	$(MAKE) simulate TEST=uart_random_test        SEED=5002
	$(MAKE) simulate TEST=uart_random_test        SEED=5003
	$(MAKE) simulate TEST=uart_random_test        SEED=5004
	$(MAKE) simulate TEST=uart_random_test        SEED=5005
	$(MAKE) simulate TEST=uart_full_coverage_test SEED=5101
	$(MAKE) simulate TEST=uart_full_coverage_test SEED=5102
	$(MAKE) simulate TEST=uart_full_coverage_test SEED=5103
	$(MAKE) simulate TEST=uart_boundary_test      SEED=5201
	$(MAKE) simulate TEST=uart_data_pattern_test  SEED=5301
	$(MAKE) coverage_report
	@echo =========================================
	@echo  SIGN-OFF CHECKLIST
	@echo  1. Errors  : grep UVM_ERROR sim/transcript
	@echo  2. Coverage: cat sim/coverage_report.txt
	@echo  3. UCDBs   : ls sim/*.ucdb
	@echo =========================================

plan_5days: compile
	$(MAKE) regression_day1
	$(MAKE) regression_day2
	$(MAKE) regression_day3
	$(MAKE) regression_day4
	$(MAKE) regression_day5
	@echo === 5-DAY PLAN COMPLETE ===

# ============================================================
# Coverage
# ============================================================
coverage_merge:
	@echo === Building ucdb file list ===
	@cd $(SIM_DIR) && ls *.ucdb | grep -v "^merged.ucdb$$" > ucdb.list
	@cat $(SIM_DIR)/ucdb.list
	cd $(SIM_DIR) && vcover merge -suppress 6854 -out merged.ucdb -inputs ucdb.list
	@echo === Merged: sim/merged.ucdb ===

coverage_report: coverage_merge
	cd $(SIM_DIR) && vcover report merged.ucdb -cvg -details \
	    -output coverage_report.txt
	@echo === Saved: sim/coverage_report.txt ===
	cd $(SIM_DIR) && vcover report merged.ucdb -cvg -details

coverage_html: coverage_merge
	cd $(SIM_DIR) && vcover report merged.ucdb -html -details \
	    -output html_coverage
	@echo === Saved: sim/html_coverage/index.html ===
	cmd //c start "" "D:\Toturials\Ky 8\Seminar_Egg_Fresh\UVM_UART_Verifacation\sim\html_coverage\index.html"

coverage_all: coverage_html coverage_report

# ============================================================
# Clean
# ============================================================
clean:
	cd $(SIM_DIR) && rm -rf work
	cd $(SIM_DIR) && rm -f *.ucdb *.txt vsim.wlf transcript modelsim.ini \
	    current_run.do ucdb.list
	cd $(SIM_DIR) && rm -rf html_coverage
	@echo === sim/ cleaned ===
