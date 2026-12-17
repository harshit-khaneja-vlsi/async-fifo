sim:
	iverilog -g2012 -o /tmp/afifo.vvp rtl/*.v tb/tb_async_fifo.v && vvp /tmp/afifo.vvp
