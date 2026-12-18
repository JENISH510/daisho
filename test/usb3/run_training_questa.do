transcript on
onerror {quit -code 1}

if {![file exists work]} {
	vlib work
}

vlog -sv -work work +incdir+../../core/usb3 \
	../../core/usb3/usb3_lfsr.v \
	../../core/usb3/usb3_descramble.v \
	../../core/usb3/usb3_scramble.v \
	../../core/usb3/usb3_pipe.v \
	../../core/usb3/usb3_ltssm.v \
	../../core/usb3/usb3_training_top.v \
	usb3_training_top_tb.v

vsim work.usb3_training_top_tb
run -all
quit -f -code 0
