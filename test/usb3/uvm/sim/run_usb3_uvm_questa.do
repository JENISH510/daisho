transcript on
onerror {quit -code 1}

if {![file exists work]} {
	vlib work
}

vlog -sv -work work +incdir+../../../../core/usb3 \
	+incdir+../env/phy_agent \
	+incdir+../env \
	+incdir+../test \
	../../../../core/usb3/usb3_lfsr.v \
	../../../../core/usb3/usb3_descramble.v \
	../../../../core/usb3/usb3_scramble.v \
	../../../../core/usb3/usb3_pipe.v \
	../../../../core/usb3/usb3_ltssm.v \
	../../../../core/usb3/usb3_training_top.v \
	../env/phy_agent/usb3_phy_agent_pkg.sv \
	../env/usb3_env_pkg.sv \
	../test/usb3_test_pkg.sv \
	../top/usb3_uvm_tb_top.sv

vsim -c -voptargs=+acc work.usb3_uvm_tb_top \
	+UVM_TESTNAME=usb3_base_test \
	-do "run -all; quit -f"
