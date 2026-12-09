CC			= iverilog
INCLUDES	= design/base_isa
FLAGS		= -Wall -Winfloop -I $(INCLUDES)
SRCS		= design/base_isa/*.v
EXE			= bin/run
WAVES		= waves/waveform.gtkw

run:
	$(CC) $(FLAGS) $(SRCS) -o $(EXE)
	vvp $(EXE)
	gtkwave $(WAVES)

clean:
	rm $(EXE)
