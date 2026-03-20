// ============================================================
// File : verif/env/uart_pkg.sv
// Clone từ i2c_pkg.sv — same include order
// ============================================================
package uart_pkg;
    `include "uvm_macros.svh"
    import uvm_pkg::*;

    // 1. Config
    `include "uart_agent_config.svh"

    // 2. Seq item — PHẢI trước tất cả file dùng nó
    `include "uart_seq_item.svh"

    // 3. Sequencer
    `include "uart_sequencer.svh"

    // 4. Driver + Monitors
    `include "uart_driver.svh"
    `include "uart_input_monitor.svh"
    `include "uart_output_monitor.svh"

    // 5. Coverage + Scoreboard
    `include "uart_coverage.svh"
    `include "uart_scoreboard.svh"

    // 6. Agent + Env
    `include "uart_agent.svh"
    `include "uart_env.svh"

    // 7. Sequences
    `include "uart_sequence.svh"

    // 8. Tests
    `include "uart_test.svh"

endpackage
