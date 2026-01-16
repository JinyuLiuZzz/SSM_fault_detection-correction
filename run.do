transcript on

# ----------------------------
# Paths (use / to avoid escape issues)
# ----------------------------
set UVM_PKG "E:/intelFPGA/20.1/modelsim_ase/verilog_src/uvm-1.2/src/uvm_pkg.sv"
set UVM_INC "E:/intelFPGA/20.1/modelsim_ase/verilog_src/uvm-1.2/src"
# 如果你的TB里 include 写的是 "uvm_macros.svh"，该文件就在 UVM_INC 目录里

# (可选) 你之前找到的 Xilinx include 目录也可以保留做备用
# set XILINX_UVM_INC "E:/Xilinx/2025.1.1/data/xsim/system_verilog/uvm_include"

# ----------------------------
# Clean & create libraries
# ----------------------------
if {[file exists work]} { vdel -lib work -all }
if {[file exists uvm ]} { vdel -lib uvm  -all }

vlib work
vmap work work

vlib uvm
vmap uvm uvm

# ----------------------------
# Compile UVM first (package must exist before import)
# ----------------------------
vlog -sv -work uvm +incdir+$UVM_INC $UVM_PKG

# ----------------------------
# Compile your design
# ----------------------------
vlog -sv -work work ../src/mac16.sv
vlog -sv -work work ../src/100MAC.sv
vlog -sv -work work ../src/Reproduction_TOP.sv

# Compile TB with include dir so `uvm_macros.svh` can be found
vlog -sv -work work -L uvm +incdir+$UVM_INC ../src/TB_Reproduction_TOP.sv

# ----------------------------
# Simulate (add uvm lib to search path)
# ----------------------------
vsim -L uvm -voptargs=+acc work.tb_Reproduction_TOP
run -all
