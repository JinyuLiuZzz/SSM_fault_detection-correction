# dump_signals.tcl
set fp [open "signals.txt" "w"]

# 1) 找到顶层实例名（你的log里是 work.tb_Reproduction_TOP）
# 2) 建议用 sim:/ 的完整层级路径
# 3) 用 -r 表示递归
set sigs [find signals -r sim:/tb_Reproduction_TOP/*]

foreach s $sigs {
    puts $fp $s
}

close $fp
#quit -f
