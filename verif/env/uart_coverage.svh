// ============================================================
// File : verif/env/uart_coverage.svh
// Clone từ i2c_coverage.svh
// Nhận từ input_monitor (stimulus)
// ============================================================
class uart_coverage extends uvm_subscriber #(uart_seq_item);
    `uvm_component_utils(uart_coverage)

    // Sampling variables
    bit [7:0] data;
    bit       is_tx;

    covergroup uart_cov;

        // ---- Coverpoint: data value ----
        CP_DATA: coverpoint data {
            bins ZERO      = {8'h00};            // all zeros
            bins MAX       = {8'hFF};            // all ones
            bins AA        = {8'hAA};            // 10101010
            bins FIFTYFIVE = {8'h55};            // 01010101
            bins MID_LOW   = {[8'h01 : 8'h7F]};  // lower half
            bins MID_HIGH  = {[8'h80 : 8'hFE]};  // upper half
        }

        // ---- Coverpoint: hướng TX/RX ----
        CP_DIR: coverpoint is_tx {
            bins TX = {1'b1};
            bins RX = {1'b0};
        }

        // ---- Cross: direction × data value ----
        CX_DIR_DATA: cross CP_DIR, CP_DATA;

    endgroup

    int total_samples;

    function new(string name, uvm_component parent);
        super.new(name, parent);
        uart_cov     = new();
        total_samples = 0;
    endfunction

    function void write(uart_seq_item t);
        data  = t.data;
        is_tx = t.is_tx;
        uart_cov.sample();
        total_samples++;
    endfunction

    function void report_phase(uvm_phase phase);
        `uvm_info("UART_COV", "============ COVERAGE REPORT ============", UVM_NONE)
        `uvm_info("UART_COV", $sformatf("  Total samples : %0d", total_samples), UVM_NONE)
        `uvm_info("UART_COV", $sformatf("  uart_cov      : %.2f%%",
            uart_cov.get_coverage()), UVM_NONE)
        `uvm_info("UART_COV", "=========================================", UVM_NONE)
    endfunction
endclass
