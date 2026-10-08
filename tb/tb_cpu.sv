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
    write_consoleh();

    reset_cpu();

    wait (inst == NUM_INSTRUCTIONS);

    $fclose(trace);
    $finish;
  end

  // tasks
  task reset_cpu(); // resets cpu
    reset = 1;
    repeat (2) @(posedge clk);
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

  // debugging tasks
  task write_consoleh();
    $display("INST\tR0\tR1\tR2\tR3\tMEM[100]\tPC");
  endtask

  task write_console();
    $display("%0d\t%0d\t%0d\t%0d\t%0d\t%0d\t%0d",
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
        write_console();
        trace_pending <= 1;
      end
    end
    
    else begin
      if (trace_pending) begin
        write_trace();
        inst <= inst + 1;
      end
      trace_pending <= 0;
    end

  end

endmodule
