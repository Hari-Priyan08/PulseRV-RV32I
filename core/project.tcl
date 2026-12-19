set root [file normalize [file dirname [info script]]]
cd $root
create_project rise_rv32i_top ./project -part xc7s50csga324-1
set_property source_mgmt_mode None [current_project]
add_files [glob rtl/*.v rtl/*.vh]
set_property include_dirs [list $root/rtl] [get_filesets sources_1]
set_property top rv32i_top [get_filesets sources_1]
add_files -fileset sim_1 [glob tb/*.v]
foreach test [glob tb/*.v] {set_property file_type SystemVerilog [get_files [file tail $test]]}
foreach file [glob -nocomplain *.hex *.expected] {
    add_files -fileset sim_1 $file
    set_property file_type {Memory Initialization Files} [get_files $file]
}
set_property verilog_define {XSIM} [get_filesets sim_1]
set_property top run_p1 [get_filesets sim_1]
puts [get_property top [get_filesets sources_1]]
puts [get_property top [get_filesets sim_1]]
close_project

