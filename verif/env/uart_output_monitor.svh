// ============================================================
// File : verif/env/uart_output_monitor.svh
// Clone từ i2c_output_monitor.svh
// Capture kết quả:
//   TX: decode serial uart_tx line (interface initial block)
//   RX: capture rx_data khi rx_data_valid (interface initial block)
// ============================================================
class uart_output_monitor extends uvm_monitor;
    `uvm_component_utils(uart_output_monitor)

    virtual uart_interface            vif;
    uvm_analysis_port #(uart_seq_item) output_port;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        uart_agent_config agent_cfg;
        if (!uvm_config_db #(uart_agent_config)::get(this, "", "agent_cfg", agent_cfg))
            `uvm_fatal("UART_OUT_MON", "Failed to get uart_agent_config!")
        vif = agent_cfg.vif;
        output_port = new("output_port", this);
    endfunction

    function void connect_phase(uvm_phase phase);
        vif.uart_output_monitor_h = this;
    endfunction

    // Callback từ interface:
    //   data      = decoded byte
    //   frame_err = stop bit error (TX) hoặc 0 (RX)
    //   is_tx     = 1 nếu từ uart_tx serial, 0 nếu từ rx_data_valid
    function void write_to_monitor(
        logic [7:0] data,
        logic       frame_err,
        logic       is_tx
    );
        uart_seq_item t;
        t           = uart_seq_item::type_id::create("t_output");
        t.data      = data;
        t.frame_err = frame_err;
        t.is_tx     = is_tx;
        output_port.write(t);
    endfunction
endclass
