transcript on
onerror {quit -code 1}

if {![file exists work]} {
	vlib work
}

vlog -sv -work work +incdir+../../core/usb3 \
	../../core/usb3/usb3_lfsr.v \
	../../core/usb3/usb3_descramble.v \
	../../core/usb3/usb3_scramble.v \
	../../core/usb3/usb3_crc.v \
	../../core/usb3/usb3_ep_ram.v \
	../../core/usb3/usb3_ep0in_ram.v \
	../../core/usb3/usb3_descrip_rom.v \
	../../core/usb3/usb3_ep.v \
	../../core/usb3/usb3_ep0.v \
	../../core/usb3/usb3_link.v \
	../../core/usb3/usb3_protocol.v \
	../../core/usb3/usb3_pipe.v \
	../../core/usb3/usb3_ltssm.v \
	../../core/usb3/usb3_training_top.v \
	../../core/usb3/usb3_top.v \
	usb3_top_tb.v

vsim work.usb3_top_tb
run -all
quit -f -code 0
