CC			= iverilog
INCLUDES	= design/base_isa
FLAGS		= -Wall -Wno-timescale -Winfloop -I $(INCLUDES)
SRCS		= design/base_isa/*.v tb/rv32itb.v
EXE			= bin/run
WAVES		= waves/tb_rv32i.vcd waves/waveform.gtkw
FILTER_PS	= instruction_decode

# Compile, simulate and open the waveform
run: simulation
	gtkwave $(WAVES)

# Compile and simulate only (prints the test results)
simulation: $(FILTER_PS)
	$(CC) $(FLAGS) $(SRCS) -o $(EXE)
	vvp $(EXE) > out.txt

# Translate filter process executable (for gtkwave)
$(FILTER_PS): | bin
	gcc -Wall -g waves/$(FILTER_PS).c -o bin/$(FILTER_PS)

# Binaries (vvp) for the built cpu
bin:
	mkdir -p bin

# Remove cpu binaries and dumpfiles
clean:
	rm -rf $(EXE) waves/*.vcd
