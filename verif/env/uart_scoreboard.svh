// ============================================================
// File : verif/env/uart_scoreboard.svh
// Clone từ i2c_scoreboard.svh
// Pattern TDPRAM: uvm_subscriber + uvm_tlm_analysis_fifo
//
// FIX: Dùng 2 FIFO RIÊNG BIỆT cho TX và RX
//   tx_input_f ← nhận TX stimulus từ input_monitor
//   rx_input_f ← nhận RX stimulus từ input_monitor
//   write()    ← nhận actual từ output_monitor, pop đúng FIFO theo is_tx
//
// Lý do: TX và RX output fires tại thời điểm khác nhau
// Nếu dùng chung 1 FIFO → TX output có thể pop RX item → mismatch sai
// ============================================================
class uart_scoreboard extends uvm_subscriber #(uart_seq_item);
    `uvm_component_utils(uart_scoreboard)

    // 2 FIFO riêng biệt cho TX và RX
    uvm_tlm_analysis_fifo #(uart_seq_item) tx_input_f;  // TX expected
    uvm_tlm_analysis_fifo #(uart_seq_item) rx_input_f;  // RX expected

    // Stats
    int tx_pass_count;
    int tx_fail_count;
    int rx_pass_count;
    int rx_fail_count;

    function new(string name, uvm_component parent);
        super.new(name, parent);
        tx_pass_count = 0; tx_fail_count = 0;
        rx_pass_count = 0; rx_fail_count = 0;
    endfunction

    function void build_phase(uvm_phase phase);
        tx_input_f = new("tx_input_f", this);
        rx_input_f = new("rx_input_f", this);
    endfunction

    // Được gọi khi output_monitor gửi kết quả actual
    function void write(uart_seq_item t);
        uart_seq_item expected;

        if (t.is_tx) begin
            // ---- TX check ----
            if (!tx_input_f.try_get(expected)) begin
                `uvm_error("UART_SCB",
                    $sformatf("TX output received but tx_input_f is empty! data=0x%02X", t.data))
                tx_fail_count++;
                return;
            end
            if (t.frame_err) begin
                tx_fail_count++;
                `uvm_error("UART_SCB",
                    $sformatf("TX FRAME ERROR! driven=0x%02X", expected.data))
            end else if (t.data !== expected.data) begin
                tx_fail_count++;
                `uvm_error("UART_SCB",
                    $sformatf("TX MISMATCH! Expected=0x%02X Got=0x%02X",
                        expected.data, t.data))
            end else begin
                tx_pass_count++;
                `uvm_info("UART_SCB",
                    $sformatf("TX PASS: 0x%02X", t.data), UVM_LOW)
            end

        end else begin
            // ---- RX check ----
            if (!rx_input_f.try_get(expected)) begin
                `uvm_error("UART_SCB",
                    $sformatf("RX output received but rx_input_f is empty! data=0x%02X", t.data))
                rx_fail_count++;
                return;
            end
            if (t.data !== expected.data) begin
                rx_fail_count++;
                `uvm_error("UART_SCB",
                    $sformatf("RX MISMATCH! Expected=0x%02X Got=0x%02X",
                        expected.data, t.data))
            end else begin
                rx_pass_count++;
                `uvm_info("UART_SCB",
                    $sformatf("RX PASS: 0x%02X", t.data), UVM_LOW)
            end
        end
    endfunction

    function void report_phase(uvm_phase phase);
        `uvm_info("UART_SCB", "========================================", UVM_NONE)
        `uvm_info("UART_SCB", $sformatf("  TX PASS : %0d", tx_pass_count), UVM_NONE)
        `uvm_info("UART_SCB", $sformatf("  TX FAIL : %0d", tx_fail_count), UVM_NONE)
        `uvm_info("UART_SCB", $sformatf("  RX PASS : %0d", rx_pass_count), UVM_NONE)
        `uvm_info("UART_SCB", $sformatf("  RX FAIL : %0d", rx_fail_count), UVM_NONE)
        `uvm_info("UART_SCB", "========================================", UVM_NONE)
        if (tx_fail_count == 0 && rx_fail_count == 0)
            `uvm_info("UART_SCB",  "  *** ALL TESTS PASSED ***", UVM_NONE)
        else
            `uvm_error("UART_SCB", "  *** TESTS FAILED ***")
    endfunction

endclass
