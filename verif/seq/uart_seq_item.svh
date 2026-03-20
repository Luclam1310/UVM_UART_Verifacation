// ============================================================
// File : verif/seq/uart_seq_item.svh
// Clone từ i2c_seq_item.svh
// UART fields: data[7:0] + is_tx (TX=1 / RX=0)
// ============================================================
class uart_seq_item extends uvm_sequence_item;
    `uvm_object_utils(uart_seq_item)

    // ---- Stimulus (rand) ----
    rand bit [7:0] data;
    rand bit       is_tx;   // 1 = TX path (DUT transmit), 0 = RX path (DUT receive)

    // ---- Response (set by output_monitor) ----
    bit frame_err;          // 1 nếu stop bit sai (TX only)

    // ---- Constraint: data distribution có trọng số ----
    // Ưu tiên corner cases để cover nhanh hơn
    constraint c_data_dist {
        data dist {
            8'h00            := 10,   // all zeros  — corner case
            8'hFF            := 10,   // all ones   — corner case
            8'hAA            := 5,    // 10101010   — walking pattern
            8'h55            := 5,    // 01010101   — walking pattern
            [8'h01 : 8'hFE]  := 70    // random giữa
        };
    }

    // ---- Constraint: TX/RX balanced 50/50 ----
    constraint c_dir_balanced {
        is_tx dist { 1'b1 := 50, 1'b0 := 50 };
    }

    function new(string name = "uart_seq_item");
        super.new(name);
        frame_err = 1'b0;
    endfunction

    function void do_copy(uvm_object rhs);
        uart_seq_item RHS;
        if (rhs == null)
            `uvm_fatal("UART_ITEM", "do_copy: null pointer")
        super.do_copy(rhs);
        if (!$cast(RHS, rhs))
            `uvm_fatal("UART_ITEM", "do_copy: wrong type")
        RHS.data      = data;
        RHS.is_tx     = is_tx;
        RHS.frame_err = frame_err;
    endfunction

    function bit do_compare(uvm_object rhs, uvm_comparer comparer);
        uart_seq_item RHS;
        if (rhs == null)
            `uvm_fatal("UART_ITEM", "do_compare: null pointer")
        if (!$cast(RHS, rhs)) return 0;
        return super.do_compare(rhs, comparer) &&
               (RHS.data  == data)             &&
               (RHS.is_tx == is_tx);
    endfunction

    function string convert2string();
        return $sformatf("dir=%s data=0x%02X frame_err=%0b",
            is_tx ? "TX" : "RX", data, frame_err);
    endfunction
endclass
