// ============================================================
// File : verif/env/uart_env.svh
// Clone từ i2c_env.svh
// Pattern TDPRAM: env chỉ tạo agent và pass config
// ============================================================
class uart_env extends uvm_env;
    `uvm_component_utils(uart_env)

    uart_agent uart_agent_h;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        virtual uart_interface vif;
        uart_agent_config agent_cfg;

        // Lấy vif từ config_db
        if (!uvm_config_db #(virtual uart_interface)::get(this, "", "vif", vif))
            `uvm_fatal("UART_ENV", "Failed to get virtual interface!")

        // Tạo agent_config và set vào config_db cho agent
        agent_cfg = new(.vif(vif), .is_active(UVM_ACTIVE));
        uvm_config_db #(uart_agent_config)::set(this, "uart_agent_h*", "agent_cfg", agent_cfg);

        uart_agent_h = uart_agent::type_id::create("uart_agent_h", this);
    endfunction
endclass
