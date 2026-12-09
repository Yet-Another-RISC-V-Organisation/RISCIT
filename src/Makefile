CC			= iverilog
INCLUDES	= design/base_isa
FLAGS		= -Wall -Winfloop -I $(INCLUDES)
SRCS		= design/base_isa/*.v
EXE			= bin/run
WAVES		= waves/waveform.gtkw
FILTER_PS	= instruction_decode

run: $(FILTER_PS)
	$(CC) $(FLAGS) $(SRCS) -o $(EXE)
	vvp $(EXE)
	gtkwave $(WAVES)

$(FILTER_PS):
	gcc -Wall -g waves/$(FILTER_PS).c -o bin/$(FILTER_PS)

clean:
	rm $(EXE)
