// ============================================================
// File : verif/env/uart_input_monitor.svh
// Clone từ i2c_input_monitor.svh
// FIX: 2 analysis ports riêng biệt cho TX và RX
//   tx_input_port → scoreboard.tx_input_f (chỉ TX items)
//   rx_input_port → scoreboard.rx_input_f (chỉ RX items)
// ============================================================
class uart_input_monitor extends uvm_monitor;
    `uvm_component_utils(uart_input_monitor)

    virtual uart_interface vif;

    // 2 ports riêng: TX và RX
    uvm_analysis_port #(uart_seq_item) tx_input_port;
    uvm_analysis_port #(uart_seq_item) rx_input_port;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        uart_agent_config agent_cfg;
        if (!uvm_config_db #(uart_agent_config)::get(this, "", "agent_cfg", agent_cfg))
            `uvm_fatal("UART_IN_MON", "Failed to get uart_agent_config!")
        vif = agent_cfg.vif;
        tx_input_port = new("tx_input_port", this);
        rx_input_port = new("rx_input_port", this);
    endfunction

    function void connect_phase(uvm_phase phase);
        vif.uart_input_monitor_h = this;
    endfunction

    // Callback từ interface: is_tx=1 → TX port, is_tx=0 → RX port
    function void write_to_monitor(logic [7:0] data, logic is_tx);
        uart_seq_item t;
        t       = uart_seq_item::type_id::create("t_input");
        t.data  = data;
        t.is_tx = is_tx;
        if (is_tx)
            tx_input_port.write(t);
        else
            rx_input_port.write(t);
    endfunction
endclass
