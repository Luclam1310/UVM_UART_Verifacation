// ============================================================
// File : verif/env/uart_agent.svh
// Clone từ i2c_agent.svh
// FIX connect_phase:
//   tx_input_port → scoreboard.tx_input_f.analysis_export
//   rx_input_port → scoreboard.rx_input_f.analysis_export
//   output_port   → scoreboard.analysis_export (write() = actual)
// ============================================================
class uart_agent extends uvm_agent;
    `uvm_component_utils(uart_agent)

    uart_agent_config      agent_cfg_h;

    uart_sequencer         uart_sequencer_h;
    uart_driver            uart_driver_h;
    uart_input_monitor     uart_input_monitor_h;
    uart_output_monitor    uart_output_monitor_h;

    uart_coverage          uart_coverage_h;
    uart_scoreboard        uart_scoreboard_h;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        if (!uvm_config_db #(uart_agent_config)::get(this, "", "agent_cfg", agent_cfg_h))
            `uvm_fatal("UART_AGENT", "Failed to get uart_agent_config!")

        is_active = agent_cfg_h.get_is_active();

        if (get_is_active() == UVM_ACTIVE) begin
            uart_sequencer_h = uart_sequencer::type_id::create("uart_sequencer_h", this);
            uart_driver_h    = uart_driver::type_id::create("uart_driver_h",       this);
        end

        uart_input_monitor_h  = uart_input_monitor::type_id::create("uart_input_monitor_h",  this);
        uart_output_monitor_h = uart_output_monitor::type_id::create("uart_output_monitor_h", this);

        uart_coverage_h   = uart_coverage::type_id::create("uart_coverage_h",   this);
        uart_scoreboard_h = uart_scoreboard::type_id::create("uart_scoreboard_h", this);
    endfunction

    function void connect_phase(uvm_phase phase);
        if (get_is_active() == UVM_ACTIVE)
            uart_driver_h.seq_item_port.connect(uart_sequencer_h.seq_item_export);

        // TX input → coverage + scoreboard TX FIFO
        uart_input_monitor_h.tx_input_port.connect(uart_coverage_h.analysis_export);
        uart_input_monitor_h.tx_input_port.connect(uart_scoreboard_h.tx_input_f.analysis_export);

        // RX input → coverage + scoreboard RX FIFO
        uart_input_monitor_h.rx_input_port.connect(uart_coverage_h.analysis_export);
        uart_input_monitor_h.rx_input_port.connect(uart_scoreboard_h.rx_input_f.analysis_export);

        // output_monitor → scoreboard.write() (actual results)
        uart_output_monitor_h.output_port.connect(uart_scoreboard_h.analysis_export);
    endfunction
endclass
