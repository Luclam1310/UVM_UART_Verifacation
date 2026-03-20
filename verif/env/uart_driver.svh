// ============================================================
// File : verif/env/uart_driver.svh
// Clone từ i2c_driver.svh
// Pattern TDPRAM: lấy vif qua agent_config, gọi task trong interface
// ============================================================
class uart_driver extends uvm_driver #(uart_seq_item);
    `uvm_component_utils(uart_driver)

    virtual uart_interface vif;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    // Pattern TDPRAM: lấy agent_config trước, rồi lấy vif từ config
    function void build_phase(uvm_phase phase);
        uart_agent_config agent_cfg;
        if (!uvm_config_db #(uart_agent_config)::get(this, "", "agent_cfg", agent_cfg))
            `uvm_fatal("UART_DRIVER", "Failed to get uart_agent_config!")
        vif = agent_cfg.vif;
    endfunction

    task run_phase(uvm_phase phase);
        uart_seq_item req;
        vif.reset_dut();
        forever begin
            seq_item_port.get_next_item(req);
            `uvm_info("UART_DRIVER",
                $sformatf("Driving: %s", req.convert2string()), UVM_MEDIUM)
            if (req.is_tx)
                vif.send_tx_req(req.data);
            else
                vif.send_rx_req(req.data);
            seq_item_port.item_done();
        end
    endtask
endclass
