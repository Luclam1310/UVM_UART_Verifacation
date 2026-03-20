// ============================================================
// File : verif/tb/tb_top.sv
// Pattern TDPRAM: top.sv — tạo interface, DUT, set config_db, run_test
// ============================================================
`timescale 1ns/1ps

module tb_top;
    `include "uvm_macros.svh"
    import uvm_pkg::*;
    import uart_pkg::*;

    // ---- Interface instance ----
    uart_interface tif();

    // ---- DUT: uart_tx ----
    uart_tx #(
        .CLK_FRE   (27),
        .BAUD_RATE (115200)
    ) dut_tx (
        .clk           (tif.clk),
        .rst_n         (tif.rst_n),
        .tx_data       (tif.tx_data),
        .tx_data_valid (tif.tx_data_valid),
        .tx_data_ready (tif.tx_data_ready),
        .tx_pin        (tif.uart_tx)
    );

    // ---- DUT: uart_rx ----
    uart_rx #(
        .CLK_FRE   (27),
        .BAUD_RATE (115200)
    ) dut_rx (
        .clk           (tif.clk),
        .rst_n         (tif.rst_n),
        .rx_data       (tif.rx_data),
        .rx_data_valid (tif.rx_data_valid),
        .rx_data_ready (tif.rx_data_ready),
        .rx_pin        (tif.uart_rx)
    );

    // ---- UVM kickoff ----
    initial begin
        uvm_config_db #(virtual uart_interface)::set(null, "*", "vif", tif);
        run_test();
    end

    // ---- Waveform dump ----
    initial begin
        $dumpfile("uart_tb.vcd");
        $dumpvars(0, tb_top);
    end

endmodule
