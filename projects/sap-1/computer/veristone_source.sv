// Single-file SystemVerilog source presented to Veristone/Yosys.
// The normal Verilator Makefile compiles these same modules as separate files.
`include "program_counter.sv"
`include "instruction_register.sv"
`include "output_register.sv"
`include "../register/register.sv"
`include "../ram/decoder_4to16.sv"
`include "../ram/ram.sv"
`include "../alu/alu.sv"
`include "../control/ring_counter.sv"
`include "../control/instruction_decoder.sv"
`include "../control/control_matrix.sv"
`include "../control/control_unit.sv"
`include "computer.sv"
