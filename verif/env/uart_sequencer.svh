// ============================================================
// File : verif/env/uart_sequencer.svh
// Clone từ i2c_sequencer.svh
// ============================================================
class uart_sequencer extends uvm_sequencer #(uart_seq_item);
    `uvm_component_utils(uart_sequencer)
    function new(string name = "uart_sequencer", uvm_component parent);
        super.new(name, parent);
    endfunction
endclass
