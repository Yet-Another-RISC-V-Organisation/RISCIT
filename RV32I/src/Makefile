CC			= iverilog
INCLUDES	= design/
FLAGS		= -Wall -Wno-timescale -Winfloop -I $(INCLUDES)
SRCS		= design/*.v testbench/tb_rv32i.v
EXE			= bin/run
WAVES		= waves/tb_rv32i.vcd waves/waveform.gtkw
FILTER_PS	= instruction_decode

run: | simulations $(FILTER_PS)
	$(CC) $(FLAGS) $(SRCS) -o $(EXE)
	vvp $(EXE) > simulations/rv32i.out
	gtkwave $(WAVES)
	
# Translate filter process executable (for gtkwave)
$(FILTER_PS): | bin
	gcc -Wall -g waves/$(FILTER_PS).c -o bin/$(FILTER_PS)

simulations:
	mkdir -p simulations

bin:
	mkdir -p bin

clean:
	rm -rf $(EXE) simulations/* waves/*.vcd
