// ============================================================
// File : verif/tb/uart_interface.sv
// Pattern TDPRAM — clone từ i2c_interface.sv
// CLK: 27MHz | BAUD: 115200 | CYCLE = 234 clocks/bit
// ============================================================
`timescale 1ns/1ps

interface uart_interface;
    `include "uvm_macros.svh"
    import uvm_pkg::*;
    import uart_pkg::*;

    // ---- DUT Signals ----
    logic        clk;
    logic        rst_n;
    logic [7:0]  tx_data;
    logic        tx_data_valid;
    logic        tx_data_ready;
    logic        uart_tx;
    logic        uart_rx;
    logic [7:0]  rx_data;
    logic        rx_data_valid;
    logic        rx_data_ready;

    // ---- 27MHz clock ----
    initial begin clk = 0; forever #18.518 clk = ~clk; end

    // CYCLE = 27_000_000 / 115200 = 234 clocks/bit
    localparam int CYCLE    = 234;
    localparam int HALF_CYC = CYCLE / 2;

    // ---- Monitor handles (set trong connect_phase) ----
    uart_input_monitor  uart_input_monitor_h;
    uart_output_monitor uart_output_monitor_h;

    // ================================================================
    // TX OUTPUT MONITOR
    // Dùng @(negedge uart_tx) an toàn vì:
    // - Process là sequential → blocked khi đang decode
    // - Chỉ report khi uart_tx LOW tại giữa start bit (xác nhận start thật)
    // - Glitch (negedge rồi uart_tx lại HIGH) → continue, không report
    //
    // FIX QUAN TRỌNG: KHÔNG dùng repeat(CYCLE*2) delay vì sẽ bỏ qua
    // byte đầu tiên. Chỉ chờ rst_n HIGH + 5 clocks để uart_tx ổn định.
    // ================================================================
    initial begin
        logic [7:0] cap_data;
        logic       frame_err;

        // Chờ rst_n HIGH (uart_tx = 1 sau reset)
        @(posedge rst_n);
        repeat(5) @(posedge clk);   // vài clocks để ổn định, KHÔNG dùng CYCLE*2

        forever begin
            // Chờ start bit
            @(negedge uart_tx);

            // Sample giữa start bit để xác nhận
            repeat(HALF_CYC) @(posedge clk);

            if (uart_tx !== 1'b0) begin
                // Glitch ngắn — bỏ qua, KHÔNG gọi write_to_monitor
                continue;
            end

            // Decode 8 bits LSB first
            frame_err = 1'b0;
            for (int i = 0; i < 8; i++) begin
                repeat(CYCLE) @(posedge clk);
                cap_data[i] = uart_tx;
            end
            // Check stop bit
            repeat(CYCLE) @(posedge clk);
            if (uart_tx !== 1'b1) frame_err = 1'b1;

            // Report kết quả (cả khi frame_err=1 vì đây là real DUT bug)
            if (uart_output_monitor_h != null)
                uart_output_monitor_h.write_to_monitor(
                    cap_data, frame_err, 1'b1 /*is_tx*/);
        end
    end

    // ================================================================
    // RX OUTPUT MONITOR
    // ================================================================
    initial begin
        forever begin
            @(posedge rx_data_valid);
            @(posedge clk);
            if (uart_output_monitor_h != null)
                uart_output_monitor_h.write_to_monitor(
                    rx_data, 1'b0, 1'b0 /*is_tx=RX*/);
        end
    end

    // ================================================================
    // Task: reset_dut
    // ================================================================
    task reset_dut();
        rst_n         = 1'b0;
        tx_data       = 8'h00;
        tx_data_valid = 1'b0;
        uart_rx       = 1'b1;
        rx_data_ready = 1'b1;
        repeat(20) @(posedge clk);
        rst_n = 1'b1;
        repeat(5) @(posedge clk);
        `uvm_info("UART_IF", "DUT Reset done", UVM_MEDIUM)
    endtask

    // ================================================================
    // Task: send_tx_req
    //
    // Timing diagram (uart_tx.sv behavior):
    // clk N:   valid=1, ready=1 → DUT: latches tx_data, S_IDLE→S_START
    // clk N+1: ready=0, tx_reg=0 (START bit, uart_tx negedge happens here)
    // clk N+1 to N+235: S_START (1 bit time)
    // ...2340 clocks total for full frame...
    // clk last: S_STOP ends, ready=1 again
    //
    // Input monitor: captured at clk N + #1 (BEFORE negedge at clk N+1)
    // Output monitor: @negedge at clk N+1 → decode ends ~2340 clocks later
    // → input_f populated BEFORE output fires → correct ordering ✓
    // ================================================================
    task send_tx_req(input logic [7:0] data);
        // Chờ DUT sẵn sàng (S_IDLE, ready=1)
        @(posedge clk);
        while (!tx_data_ready) @(posedge clk);

        // Drive data + valid
        tx_data       = data;
        tx_data_valid = 1'b1;

        // Chờ 1 clock: tại đây DUT đã sample valid+data
        // Lúc này tx_reg vẫn = 1 (uart_tx HIGH) → negedge chưa xảy ra
        @(posedge clk);
        #1; // vào NBA region: data ổn định 100%

        // Capture stimulus: guaranteed BEFORE uart_tx negedge (xảy ra ở clk tiếp)
        if (uart_input_monitor_h != null)
            uart_input_monitor_h.write_to_monitor(tx_data, 1'b1);

        // Drop valid NGAY (DUT đã latch rồi, tránh latch lại khi về S_IDLE)
        tx_data_valid = 1'b0;

        // Chờ DUT transmit xong → ready HIGH lại (end of S_STOP)
        while (!tx_data_ready) @(posedge clk);
        repeat(5) @(posedge clk);
    endtask

    // ================================================================
    // Task: send_rx_req
    // ================================================================
    task send_rx_req(input logic [7:0] data);
        // Notify input_monitor TRƯỚC khi drive serial
        if (uart_input_monitor_h != null)
            uart_input_monitor_h.write_to_monitor(data, 1'b0);

        // Start bit
        uart_rx = 1'b0;
        repeat(CYCLE) @(posedge clk);
        // 8 data bits LSB first
        for (int i = 0; i < 8; i++) begin
            uart_rx = data[i];
            repeat(CYCLE) @(posedge clk);
        end
        // Stop bit
        uart_rx = 1'b1;
        repeat(CYCLE) @(posedge clk);

        // Chờ DUT nhận xong
        fork
            begin : w_valid   @(posedge rx_data_valid); end
            begin : w_timeout repeat(CYCLE*4) @(posedge clk); end
        join_any
        disable fork;
        repeat(5) @(posedge clk);
    endtask

endinterface
