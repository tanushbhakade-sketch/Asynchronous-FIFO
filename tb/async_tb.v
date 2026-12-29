`timescale 100ns/1ps

module tb_asynchronous_fifo;

  parameter DEPTH      = 8;
  parameter DATA_WIDTH = 8;

  reg                   wclk, wrst_n;
  reg                   rclk, rrst_n;
  reg                   w_en, r_en;
  reg  [DATA_WIDTH-1:0] data_in;
  wire [DATA_WIDTH-1:0] data_out;
  wire                  full, empty;
  
  asynchronous_fifo #(
    .DEPTH(DEPTH),
    .DATA_WIDTH(DATA_WIDTH)
  ) dut (
    .wclk(wclk),
    .wrst_n(wrst_n),
    .rclk(rclk),
    .rrst_n(rrst_n),
    .w_en(w_en),
    .r_en(r_en),
    .data_in(data_in),
    .data_out(data_out),
    .full(full),
    .empty(empty)
  );

  // Clock generation: wclk = 100 MHz (10ns period), rclk = 50 MHz (20ns period)
  initial 
    begin
    wclk = 0;
  forever #5 wclk = ~wclk;
    end

  initial 
    begin
    rclk = 0;
  forever #10 rclk = ~rclk;
    end

  integer i;

  initial 
    begin
    // Waveform dump (for GTKWave / EDA Playground)
    $dumpfile("async_fifo.vcd");
    $dumpvars(0, tb_asynchronous_fifo);
    
    wrst_n  = 0;
    rrst_n  = 0;
    w_en    = 0;
    r_en    = 0;
    data_in = 0;

    // Hold reset for a few clock cycles
    #25;
    wrst_n = 1;
    rrst_n = 1;

    $display("\n--- Writing Data ---");
    for (i = 0; i < 10; i = i + 1) begin
      @(posedge wclk);
      if (!full) begin
        w_en    <= 1;
        data_in <= i + 8'h10; // Write 0x10, 0x11, 0x12...
        $display("[%0t] WRITE: data = %h, full = %b", $time, i + 8'h10, full);
      end 
      else 
        begin
        w_en <= 0;
        $display("[%0t] FIFO FULL! Skipping write %h", $time, i + 8'h10);
      end
    end

    @(posedge wclk);
    w_en <= 0;
    #40;
    
    $display("\n--- Reading Data ---");
    for (i = 0; i < 10; i = i + 1) begin
      @(posedge rclk);
      if (!empty) begin
        r_en <= 1;
        $display("[%0t] READ : data = %h, empty = %b", $time, data_out, empty);
      end 
      else 
        begin
        r_en <= 0;
        $display("[%0t] FIFO EMPTY! Skipping read", $time);
      end
    end

    @(posedge rclk);
    r_en <= 0;

    #50;
    $display("\nSimulation finished.");
    $finish;
  end

endmodule
