// ============================================================
// File : verif/env/uart_agent_config.svh
// Clone từ i2c_agent_config.svh
// ============================================================
class uart_agent_config;
    virtual uart_interface            vif;
    protected uvm_active_passive_enum is_active;

    function new(
        virtual uart_interface        vif,
        uvm_active_passive_enum       is_active = UVM_ACTIVE
    );
        this.vif       = vif;
        this.is_active = is_active;
    endfunction

    function uvm_active_passive_enum get_is_active();
        return is_active;
    endfunction
endclass
