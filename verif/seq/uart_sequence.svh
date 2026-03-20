// ============================================================
// File : verif/seq/uart_sequence.svh
// Clone cấu trúc từ i2c_sequence.svh (5-Day Plan)
// ============================================================

// ============================================================
// Base sequence — helper tasks dùng chung
// ============================================================
class uart_base_sequence extends uvm_sequence #(uart_seq_item);
    `uvm_object_utils(uart_base_sequence)

    function new(string name = "uart_base_sequence");
        super.new(name);
    endfunction

    // Gửi 1 TX directed với giá trị cụ thể
    task send_tx_directed(input bit [7:0] data_val);
        uart_seq_item req;
        req = uart_seq_item::type_id::create("req_td");
        start_item(req);
        if (!req.randomize() with { is_tx == 1'b1; data == data_val; })
            `uvm_fatal("SEQ", "randomize failed")
        finish_item(req);
    endtask

    // Gửi 1 RX directed với giá trị cụ thể
    task send_rx_directed(input bit [7:0] data_val);
        uart_seq_item req;
        req = uart_seq_item::type_id::create("req_rd");
        start_item(req);
        if (!req.randomize() with { is_tx == 1'b0; data == data_val; })
            `uvm_fatal("SEQ", "randomize failed")
        finish_item(req);
    endtask

    // Gửi 1 fully random transaction
    task send_random();
        uart_seq_item req;
        req = uart_seq_item::type_id::create("req_r");
        start_item(req);
        if (!req.randomize()) `uvm_fatal("SEQ", "randomize failed")
        finish_item(req);
    endtask

    task body(); endtask
endclass

// ============================================================
// NGÀY 1 — uart_tx_write_sequence
// Directed TX: boundary values + random (giống i2c_write_sequence)
// ============================================================
class uart_tx_write_sequence extends uart_base_sequence;
    `uvm_object_utils(uart_tx_write_sequence)
    int unsigned num_transactions = 10;

    function new(string name = "uart_tx_write_sequence");
        super.new(name);
    endfunction

    task body();
        uart_seq_item req;
        `uvm_info("UART_SEQ", "*** TX WRITE SEQUENCE ***", UVM_LOW)
        // Directed boundary — đảm bảo ZERO+MAX bins covered
        send_tx_directed(8'h00);
        send_tx_directed(8'hFF);
        send_tx_directed(8'hAA);
        send_tx_directed(8'h55);
        // Random TX
        repeat(num_transactions) begin
            req = uart_seq_item::type_id::create("req");
            start_item(req);
            if (!req.randomize() with { is_tx == 1'b1; })
                `uvm_fatal("SEQ", "randomize failed")
            finish_item(req);
        end
    endtask
endclass

// ============================================================
// NGÀY 1 — uart_rx_read_sequence
// Directed RX: boundary + random (giống i2c_read_sequence)
// ============================================================
class uart_rx_read_sequence extends uart_base_sequence;
    `uvm_object_utils(uart_rx_read_sequence)
    int unsigned num_transactions = 10;

    function new(string name = "uart_rx_read_sequence");
        super.new(name);
    endfunction

    task body();
        uart_seq_item req;
        `uvm_info("UART_SEQ", "*** RX READ SEQUENCE ***", UVM_LOW)
        send_rx_directed(8'h00);
        send_rx_directed(8'hFF);
        send_rx_directed(8'hAA);
        send_rx_directed(8'h55);
        repeat(num_transactions) begin
            req = uart_seq_item::type_id::create("req");
            start_item(req);
            if (!req.randomize() with { is_tx == 1'b0; })
                `uvm_fatal("SEQ", "randomize failed")
            finish_item(req);
        end
    endtask
endclass

// ============================================================
// NGÀY 1 — uart_boundary_sequence
// Tất cả corner cases TX+RX (giống i2c_boundary_sequence)
// ============================================================
class uart_boundary_sequence extends uart_base_sequence;
    `uvm_object_utils(uart_boundary_sequence)

    function new(string name = "uart_boundary_sequence");
        super.new(name);
    endfunction

    task body();
        `uvm_info("UART_SEQ", "*** BOUNDARY SEQUENCE ***", UVM_LOW)
        // TX boundary
        send_tx_directed(8'h00);
        send_tx_directed(8'hFF);
        send_tx_directed(8'hAA);
        send_tx_directed(8'h55);
        // RX boundary
        send_rx_directed(8'h00);
        send_rx_directed(8'hFF);
        send_rx_directed(8'hAA);
        send_rx_directed(8'h55);
        // Walking bits TX
        for (int i = 0; i < 8; i++) send_tx_directed(8'h01 << i);
        for (int i = 0; i < 8; i++) send_tx_directed(~(8'h01 << i));
    endtask
endclass

// ============================================================
// NGÀY 1 — uart_alternating_sequence
// Xen kẽ TX và RX (giống i2c_alternating_sequence)
// ============================================================
class uart_alternating_sequence extends uart_base_sequence;
    `uvm_object_utils(uart_alternating_sequence)
    int unsigned num_pairs = 10;

    function new(string name = "uart_alternating_sequence");
        super.new(name);
    endfunction

    task body();
        uart_seq_item req_tx, req_rx;
        `uvm_info("UART_SEQ", "*** ALTERNATING TX/RX SEQUENCE ***", UVM_LOW)
        // Boundary pairs trước
        send_tx_directed(8'h00); send_rx_directed(8'h00);
        send_tx_directed(8'hFF); send_rx_directed(8'hFF);
        // Random alternating pairs
        repeat(num_pairs) begin
            req_tx = uart_seq_item::type_id::create("req_tx");
            start_item(req_tx);
            if (!req_tx.randomize() with { is_tx == 1'b1; })
                `uvm_fatal("SEQ", "randomize failed")
            finish_item(req_tx);

            req_rx = uart_seq_item::type_id::create("req_rx");
            start_item(req_rx);
            if (!req_rx.randomize() with { is_tx == 1'b0; })
                `uvm_fatal("SEQ", "randomize failed")
            finish_item(req_rx);
        end
    endtask
endclass

// ============================================================
// NGÀY 2 — uart_random_sequence
// Constrained random TX+RX (giống i2c_random_sequence)
// ============================================================
class uart_random_sequence extends uart_base_sequence;
    `uvm_object_utils(uart_random_sequence)
    int unsigned num_transactions = 50;

    function new(string name = "uart_random_sequence");
        super.new(name);
    endfunction

    task body();
        uart_seq_item req;
        `uvm_info("UART_SEQ", $sformatf(
            "*** RANDOM: 4 directed + %0d random ***", num_transactions), UVM_LOW)
        // Boundary trước (đảm bảo bins covered)
        send_tx_directed(8'h00); send_rx_directed(8'h00);
        send_tx_directed(8'hFF); send_rx_directed(8'hFF);
        // Constrained random TX+RX mix
        repeat(num_transactions) begin
            req = uart_seq_item::type_id::create("req");
            start_item(req);
            if (!req.randomize()) `uvm_fatal("SEQ", "randomize failed")
            finish_item(req);
        end
    endtask
endclass

// ============================================================
// NGÀY 2 — uart_stress_sequence
// Nhiều transactions liên tiếp (giống i2c_stress_sequence)
// ============================================================
class uart_stress_sequence extends uart_base_sequence;
    `uvm_object_utils(uart_stress_sequence)
    int unsigned num_transactions = 100;

    function new(string name = "uart_stress_sequence");
        super.new(name);
    endfunction

    task body();
        uart_seq_item req;
        `uvm_info("UART_SEQ", $sformatf(
            "*** STRESS: %0d rapid transactions ***", num_transactions), UVM_LOW)
        repeat(num_transactions) begin
            req = uart_seq_item::type_id::create("req");
            start_item(req);
            if (!req.randomize()) `uvm_fatal("SEQ", "randomize failed")
            finish_item(req);
        end
    endtask
endclass

// ============================================================
// NGÀY 2 — uart_all_bytes_sequence
// Quét 0x00→0xFF (giống i2c_addr_sweep_sequence)
// ============================================================
class uart_all_bytes_sequence extends uart_base_sequence;
    `uvm_object_utils(uart_all_bytes_sequence)

    function new(string name = "uart_all_bytes_sequence");
        super.new(name);
    endfunction

    task body();
        `uvm_info("UART_SEQ", "*** ALL BYTES TX: 0x00 to 0xFF ***", UVM_LOW)
        // TX sweep toàn bộ 256 giá trị
        for (int i = 0; i <= 255; i++)
            send_tx_directed(i[7:0]);
        // RX boundary check
        send_rx_directed(8'h00);
        send_rx_directed(8'h80);
        send_rx_directed(8'hFF);
    endtask
endclass

// ============================================================
// NGÀY 3 — uart_back2back_sequence
// Liên tiếp không gap (giống i2c_back2back_sequence)
// ============================================================
class uart_back2back_sequence extends uart_base_sequence;
    `uvm_object_utils(uart_back2back_sequence)
    int unsigned num_transactions = 50;

    function new(string name = "uart_back2back_sequence");
        super.new(name);
    endfunction

    task body();
        uart_seq_item req;
        `uvm_info("UART_SEQ", $sformatf(
            "*** BACK2BACK: %0d transactions ***", num_transactions), UVM_LOW)
        send_tx_directed(8'h00); send_rx_directed(8'h00);
        send_tx_directed(8'hFF); send_rx_directed(8'hFF);
        repeat(num_transactions) begin
            req = uart_seq_item::type_id::create("req");
            start_item(req);
            if (!req.randomize()) `uvm_fatal("SEQ", "randomize failed")
            finish_item(req);
        end
    endtask
endclass

// ============================================================
// NGÀY 3 — uart_data_pattern_sequence
// Walking-1, Walking-0, Checkerboard (giống i2c_data_pattern_sequence)
// ============================================================
class uart_data_pattern_sequence extends uart_base_sequence;
    `uvm_object_utils(uart_data_pattern_sequence)

    function new(string name = "uart_data_pattern_sequence");
        super.new(name);
    endfunction

    task body();
        `uvm_info("UART_SEQ", "*** DATA PATTERNS: walking-1, walking-0, checker ***", UVM_LOW)
        // TX: Walking-1
        for (int i = 0; i < 8; i++) send_tx_directed(8'h01 << i);
        // TX: Walking-0
        for (int i = 0; i < 8; i++) send_tx_directed(~(8'h01 << i));
        // TX: Checkerboard
        send_tx_directed(8'hAA); send_tx_directed(8'h55);
        // RX: same patterns
        for (int i = 0; i < 8; i++) send_rx_directed(8'h01 << i);
        for (int i = 0; i < 8; i++) send_rx_directed(~(8'h01 << i));
        send_rx_directed(8'hAA); send_rx_directed(8'h55);
    endtask
endclass

// ============================================================
// NGÀY 4/5 — uart_full_coverage_sequence
// Guaranteed 100% coverage: directed + heavy random
// (giống i2c_full_coverage_sequence)
// ============================================================
class uart_full_coverage_sequence extends uart_base_sequence;
    `uvm_object_utils(uart_full_coverage_sequence)
    int unsigned num_random = 50;

    function new(string name = "uart_full_coverage_sequence");
        super.new(name);
    endfunction

    task body();
        uart_seq_item req;
        `uvm_info("UART_SEQ", "*** FULL COVERAGE SEQUENCE ***", UVM_LOW)

        // ---- TX: cover tất cả CP_DATA bins ----
        send_tx_directed(8'h00);   // ZERO
        send_tx_directed(8'hFF);   // MAX
        send_tx_directed(8'hAA);   // AA
        send_tx_directed(8'h55);   // FIFTYFIVE
        send_tx_directed(8'h40);   // MID_LOW
        send_tx_directed(8'hC0);   // MID_HIGH

        // ---- RX: cover CP_DIR=RX × tất cả CP_DATA bins ----
        send_rx_directed(8'h00);
        send_rx_directed(8'hFF);
        send_rx_directed(8'hAA);
        send_rx_directed(8'h55);
        send_rx_directed(8'h40);
        send_rx_directed(8'hC0);

        // ---- Random để fill cross bins CX_DIR_DATA ----
        repeat(num_random) begin
            req = uart_seq_item::type_id::create("req");
            start_item(req);
            if (!req.randomize()) `uvm_fatal("SEQ", "randomize failed")
            finish_item(req);
        end
    endtask
endclass
