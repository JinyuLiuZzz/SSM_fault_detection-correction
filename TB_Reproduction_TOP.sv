`timescale 1ns/1ps
import uvm_pkg::*;
`include "uvm_macros.svh"

typedef struct packed {
  bit do_inject;   // 是否触发注错
  int rid;         // 第几个MAC（0..99）
  int bit_idx;     // 第几位（0..15）
} inj_sel_t;

module tb_Reproduction_TOP;

  localparam int N = 100;

  logic signed [15:0] a [N];
  logic signed [15:0] b [N];

  logic signed [15:0] result_output_reg;
  logic              fault_flag;

  Reproduction_TOP dut (
    .a(a),
    .b(b),
    .result_output_reg(result_output_reg)//,
    //.fault_flag(1'b0)
  );

  // ----------------------------
  // 清零
  // ----------------------------
  task automatic clear_inputs();
    for (int i = 0; i < N; i++) begin
      a[i] = '0;
      b[i] = '0;
    end
    #20;
  endtask

  // ------------------------------------------------------------
  //function按 BER 决定是否注错，并随机出 (rid, bit_idx)，每次最多 1 bit 出错
  // ------------------------------------------------------------
  function automatic inj_sel_t pick_injection(input real ber);
    
    inj_sel_t r;
    real u;
    real p_event;
    int total_bits;

    r.do_inject = 1'b0;
    r.rid       = -1;
    r.bit_idx   = -1;

    total_bits = N * 16;
    p_event    = ber * total_bits;//

    $display("total_bits = %d",total_bits);
    $display("p_event = %d",p_event);

    if (2.0 > p_event > 0.0) p_event = 1;

    u = $urandom() / real'(32'hFFFF_FFFF);
    $display("u = %d",u);

    if (u < p_event) begin
      r.do_inject = 1'b1;
      r.rid       = $urandom_range(0, N-1);
      r.bit_idx   = $urandom_range(0, 15);
    end

    return r;
  endfunction

  // ------------------------------------------------------------
  //function 的结果联动到 force（翻转该bit）纯组合
  // ------------------------------------------------------------
  task automatic force_selected_bit(input inj_sel_t sel);

    bit ok;
    string path;
    logic [1023:0] cur, nxt;
    if (!sel.do_inject) return;
    if (sel.rid < 0 || sel.rid >= N) return;
    if (sel.bit_idx < 0 || sel.bit_idx > 15) return;

    path = $sformatf("tb_Reproduction_TOP.dut.u_fault_pack100mac.genblk1[%0d].u_mac16.y",
                     sel.rid);

    ok = uvm_hdl_read(path, cur);
    if (!ok) begin
      $error("[FI] read failed: %s", path);
      return;
    end

    nxt = cur;
    nxt[sel.bit_idx] = ~cur[sel.bit_idx];
    $display("Before fault: y[%0d]=%0d", sel.rid, dut.u_fault_pack100mac.y[sel.rid]);
    ok = uvm_hdl_force(path, nxt);
    if (!ok) begin
      $error("[FI] force failed: %s", path);
      return;
    end

    $display("[FI] injected: rid=%0d bit=%0d path=%s  (p_event approx)",sel.rid, sel.bit_idx, path);
  endtask


  // force 了一个path,release 那一个
  task automatic release_one_mac_y(input int rid);

    bit ok;
    string path;
$display("task automatic release_one_mac_y");
    path = $sformatf("tb_Reproduction_TOP.dut.u_fault_pack100mac.genblk1[%0d].u_mac16.y", rid);
    ok = uvm_hdl_release(path);
    if (!ok) $warning("[FI] release failed: %s", path);
  endtask

  // ----------------------------
  // 主 stimulus
  // ----------------------------
  initial begin

    inj_sel_t sel;
    $display("=== TB start ===");
    process::self().srandom(32'h1234_5678);

    clear_inputs();
    #100;

    // 正常运行
    for (int i = 0; i < 1; i++) begin
      gen_rand_ab_seeded();
      #5;
      $display("=== %0d times gen inputs ===; y[1]=%0d", i, dut.u_fault_pack100mac.y[1]);
      #100;
    end

    /*clear_inputs();
    #100;*/

    // 按 BER 选一次注错，并 force ber=1e-5
    process::self().srandom(32'h1234_5678);
    sel = pick_injection(1e-5);

    if (sel.do_inject) begin
      force_selected_bit(sel);
      #5;
      $display("After fault: y[%0d]=%0d", sel.rid, dut.u_fault_pack100mac.y[sel.rid]);

      //release all
      release_one_mac_y(sel.rid);
      $display("After release: y[%0d]=%0d", sel.rid, dut.u_fault_pack100mac.y[sel.rid]);
    end else begin
      $display("[FI] no injection this step");
    end
	#500
    // 继续跑
    /*for (int i = 0; i < 10; i++) begin
      gen_rand_ab_seeded();
      #5;
      //$display("=== %0d times gen fault inputs ===; y[1]=%0d", i, dut.u_fault_pack100mac.y[1]);
      #100;
    end*/

    $display("=== TB END ===");
    $stop;
  end

  task automatic gen_rand_ab_seeded();
    for (integer i = 0; i < N; i++) begin
        a[i] = $urandom_range(-32768, 32767);
        b[i] = $urandom_range(-32768, 32767);
    end
  endtask

endmodule
