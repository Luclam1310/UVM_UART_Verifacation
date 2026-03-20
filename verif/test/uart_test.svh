// ============================================================
// File : verif/test/uart_test.svh
// Clone cấu trúc từ i2c_test.svh (5-Day Plan)
// ============================================================

// ============================================================
// Base test — tất cả tests kế thừa từ đây
// ============================================================
class uart_base_test extends uvm_test;
    `uvm_component_utils(uart_base_test)

    uart_env uart_env_h;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        virtual uart_interface vif;
        if (!uvm_config_db #(virtual uart_interface)::get(this, "", "vif", vif))
            `uvm_fatal("UART_TEST", "Failed to get virtual interface!")
        uvm_config_db #(virtual uart_interface)::set(this, "uart_env_h*", "vif", vif);
        uart_env_h = uart_env::type_id::create("uart_env_h", this);
    endfunction

    // Shortcut lấy sequencer
    function uart_sequencer get_sequencer();
        return uart_env_h.uart_agent_h.uart_sequencer_h;
    endfunction

    function void end_of_elaboration_phase(uvm_phase phase);
        uvm_top.print_topology();
    endfunction
endclass

// ============================================================
// NGÀY 1 — Sanity Tests
// ============================================================

class uart_tx_write_test extends uart_base_test;
    `uvm_component_utils(uart_tx_write_test)
    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction
    task run_phase(uvm_phase phase);
        uart_tx_write_sequence seq;
        seq = uart_tx_write_sequence::type_id::create("seq");
        phase.raise_objection(this);
        `uvm_info("TEST", "=== DAY1: uart_tx_write_test ===", UVM_NONE)
        seq.start(get_sequencer());
        phase.drop_objection(this);
    endtask
endclass

class uart_rx_read_test extends uart_base_test;
    `uvm_component_utils(uart_rx_read_test)
    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction
    task run_phase(uvm_phase phase);
        uart_rx_read_sequence seq;
        seq = uart_rx_read_sequence::type_id::create("seq");
        phase.raise_objection(this);
        `uvm_info("TEST", "=== DAY1: uart_rx_read_test ===", UVM_NONE)
        seq.start(get_sequencer());
        phase.drop_objection(this);
    endtask
endclass

class uart_boundary_test extends uart_base_test;
    `uvm_component_utils(uart_boundary_test)
    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction
    task run_phase(uvm_phase phase);
        uart_boundary_sequence seq;
        seq = uart_boundary_sequence::type_id::create("seq");
        phase.raise_objection(this);
        `uvm_info("TEST", "=== DAY1: uart_boundary_test ===", UVM_NONE)
        seq.start(get_sequencer());
        phase.drop_objection(this);
    endtask
endclass

class uart_alternating_test extends uart_base_test;
    `uvm_component_utils(uart_alternating_test)
    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction
    task run_phase(uvm_phase phase);
        uart_alternating_sequence seq;
        seq = uart_alternating_sequence::type_id::create("seq");
        phase.raise_objection(this);
        `uvm_info("TEST", "=== DAY1: uart_alternating_test ===", UVM_NONE)
        seq.start(get_sequencer());
        phase.drop_objection(this);
    endtask
endclass

// ============================================================
// NGÀY 2 — Constrained Random Tests
// ============================================================

class uart_random_test extends uart_base_test;
    `uvm_component_utils(uart_random_test)
    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction
    task run_phase(uvm_phase phase);
        uart_random_sequence seq;
        seq = uart_random_sequence::type_id::create("seq");
        phase.raise_objection(this);
        `uvm_info("TEST", "=== DAY2: uart_random_test ===", UVM_NONE)
        seq.start(get_sequencer());
        phase.drop_objection(this);
    endtask
endclass

class uart_stress_test extends uart_base_test;
    `uvm_component_utils(uart_stress_test)
    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction
    task run_phase(uvm_phase phase);
        uart_stress_sequence seq;
        seq = uart_stress_sequence::type_id::create("seq");
        phase.raise_objection(this);
        `uvm_info("TEST", "=== DAY2: uart_stress_test ===", UVM_NONE)
        seq.start(get_sequencer());
        phase.drop_objection(this);
    endtask
endclass

class uart_all_bytes_test extends uart_base_test;
    `uvm_component_utils(uart_all_bytes_test)
    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction
    task run_phase(uvm_phase phase);
        uart_all_bytes_sequence seq;
        seq = uart_all_bytes_sequence::type_id::create("seq");
        phase.raise_objection(this);
        `uvm_info("TEST", "=== DAY2: uart_all_bytes_test ===", UVM_NONE)
        seq.start(get_sequencer());
        phase.drop_objection(this);
    endtask
endclass

// ============================================================
// NGÀY 3 — Coverage Closure Tests
// ============================================================

class uart_full_coverage_test extends uart_base_test;
    `uvm_component_utils(uart_full_coverage_test)
    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction
    task run_phase(uvm_phase phase);
        uart_full_coverage_sequence seq;
        seq = uart_full_coverage_sequence::type_id::create("seq");
        phase.raise_objection(this);
        `uvm_info("TEST", "=== DAY3: uart_full_coverage_test ===", UVM_NONE)
        seq.start(get_sequencer());
        phase.drop_objection(this);
    endtask
endclass

class uart_back2back_test extends uart_base_test;
    `uvm_component_utils(uart_back2back_test)
    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction
    task run_phase(uvm_phase phase);
        uart_back2back_sequence seq;
        seq = uart_back2back_sequence::type_id::create("seq");
        phase.raise_objection(this);
        `uvm_info("TEST", "=== DAY3: uart_back2back_test ===", UVM_NONE)
        seq.start(get_sequencer());
        phase.drop_objection(this);
    endtask
endclass

class uart_data_pattern_test extends uart_base_test;
    `uvm_component_utils(uart_data_pattern_test)
    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction
    task run_phase(uvm_phase phase);
        uart_data_pattern_sequence seq;
        seq = uart_data_pattern_sequence::type_id::create("seq");
        phase.raise_objection(this);
        `uvm_info("TEST", "=== DAY3: uart_data_pattern_test ===", UVM_NONE)
        seq.start(get_sequencer());
        phase.drop_objection(this);
    endtask
endclass
