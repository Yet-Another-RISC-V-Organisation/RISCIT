CC			= iverilog
INCLUDES	= design/base_isa
FLAGS		= -Wall -Wno-timescale -Winfloop -I $(INCLUDES)
SRCS		= design/base_isa/*.v tb/rv32itb.v
EXE			= bin/run
WAVES		= waves/waveform.gtkw
FILTER_PS	= instruction_decode

# compile + simulate + open the waveform
run: sim
	gtkwave $(WAVES)

# compile + simulate only (prints the test results)
sim: $(FILTER_PS)
	$(CC) $(FLAGS) $(SRCS)
	vvp a.out >out.txt

$(FILTER_PS): | bin
	gcc -Wall -g waves/$(FILTER_PS).c -o bin/$(FILTER_PS)

bin:
	mkdir -p bin

clean:
	rm -rf bin dump.vcd