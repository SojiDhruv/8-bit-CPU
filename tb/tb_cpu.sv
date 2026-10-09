module tb_cpu;

  timeunit 1ns;
  timeprecision 1ps;

  localparam NUM_INSTRUCTIONS = 9;

  logic clk;
  logic reset;

  int trace;
  int inst;
  logic trace_pending;

  // DUT
  cpu dut (
    .clk(clk),
    .reset(reset)
  );

  // clock generation
  initial begin
    clk = 0;
    forever #5ns clk = ~clk;
  end

  // main test sequence
  initial begin
    reset = 0;

    trace = $fopen("traces/rtl_trace.log", "w");
    if (trace == 0) $display("ERROR: File was not opened successfully");

    write_header();

    reset_cpu();

    wait (inst == NUM_INSTRUCTIONS);

    $fclose(trace);
    $finish;
  end

  // tasks
  task reset_cpu(); // resets cpu
    reset = 1;
    repeat (2) @(posedge clk);
    @(negedge clk);
    reset = 0;
  endtask

  task write_header();
    $fdisplay(trace, "INST\tR0\tR1\tR2\tR3\tMEM[100]\tPC");
  endtask

  task write_trace();
    $fdisplay(
        trace,
        "%0d\t%0d\t%0d\t%0d\t%0d\t%0d\t%0d",
        inst,
        dut.u_datapath.u_rf.register_file[0],
        dut.u_datapath.u_rf.register_file[1],
        dut.u_datapath.u_rf.register_file[2],
        dut.u_datapath.u_rf.register_file[3],
        dut.u_datapath.u_data_mem.data_mem[100],
        dut.u_datapath.pc);
  endtask

  // sequential test sequence
  always @(posedge clk or negedge clk) begin

    if (clk) begin
      if(dut.u_controls.ctrl.op_complete) begin
        trace_pending <= 1;
      end

      //debugging register and memory update procedure
      $display("t=%0t state=%0d ld_reg=%0d ld_mem=%0d dr=%0d ir1=%0d ir2=%0d",
        $time,
        dut.u_controls.current_state,
        dut.u_controls.ctrl.ld_reg,
        dut.u_controls.ctrl.ld_mem,
        dut.u_controls.inst.dr,
        dut.u_datapath.ir1,
        dut.u_datapath.ir2
      );

      if(dut.u_controls.ctrl.ld_reg)
        $display(
            "  REG WRITE: dr=%0d data=%0d",
            dut.u_controls.inst.dr,
            dut.u_datapath.reg_in
        );

      if (dut.u_controls.ctrl.ld_mem)
        $display(
            "  MEM WRITE: addr=%0d data=%0d",
            dut.u_datapath.mar,
            dut.u_datapath.mdr
        );

    end
    
    else begin
      if (trace_pending) begin
        write_trace();
        //$display("Trace write happens now");
        inst <= inst + 1;
      end
      trace_pending <= 0;
    end

  end

endmodule
