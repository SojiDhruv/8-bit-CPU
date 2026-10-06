#include <iostream>
#include <cstdint>
#include <array>
#include <vector>
#include <string>
#include <fstream>
#include <filesystem>
#include "reference.hpp"

int main(void){
  std::ofstream trace("../traces/reference_trace.log");
  if (!trace){
    std::cerr << "Could not open reference_trace.log\n";
    return 1;
  }

  CPU cpu_model;
  decodedInst curr_inst;

  std::vector<uint8_t> program;

  program = Read_File("../program/program.bin");
  int num_rows = program.size();
  int num_inst = 0;

  Processor_Init(program, cpu_model);

  std::cout << "INST\tR0\tR1\tR2\tR3\tMEM[100]\tPC\n";
  trace << "INST\tR0\tR1\tR2\tR3\tMEM[100]\tPC\n";

  while (cpu_model.PC < num_rows){
    Fetch(cpu_model);
    Decode(cpu_model, curr_inst);
    Execute(cpu_model, curr_inst);
    Print_Console(cpu_model, num_inst);
    Print_Trace(trace, cpu_model, num_inst);
    num_inst++;
  }
  return 0;
}


std::vector<uint8_t> Read_File(const std::string& filename){
  std::ifstream file(filename, std::ios::binary);

  // get size of file
  auto file_size = std::filesystem::file_size(filename);
  
  // read file
  std::vector<uint8_t> file_data(file_size);
  file.read(reinterpret_cast<char*>(file_data.data()),file_size); 
  return file_data;
}

void Processor_Init(std::vector<uint8_t> fileArray, CPU& model){
  model.RegisterFile.fill(0);
  model.DataMemory.fill(0);
  model.PC = 0;
  model.IR1 = 0;
  model.IR2 = 0;
  model.Z = false; 

  int count = 0;
  while (count < MEM_SIZE && count < fileArray.size()){
    model.InstructionMemory[count] = fileArray[count];    count++; 
  }
}

void Fetch(CPU& model){
  model.IR1 = model.InstructionMemory[model.PC];
  model.IR2 = model.InstructionMemory[model.PC + 1];
}

void Decode(CPU& model, decodedInst& inst){
  inst.opcode = (model.IR1 & (0b111 << 5)) >> 5;
  inst.dr = (model.IR1 & (0b11 << 2)) >> 2;
  inst.sr = model.IR1 & 0b11;
  inst.ld_imm = model.IR1 & (1 << 4); // no downshift because boolean

  if (inst.opcode == 5 || (inst.opcode == 6 && inst.ld_imm)) {
    model.PC += 2;
  } else if (inst.opcode == 7 && model.Z == true){
    model.PC = model.IR2;
  } else {
    model.PC++;
  }
}

void Execute(CPU& model, decodedInst& inst){
  switch (inst.opcode){
    case 0:
      model.RegisterFile[inst.dr] += model.RegisterFile[inst.sr];
      break;
    case 1:
      model.RegisterFile[inst.dr] -= model.RegisterFile[inst.sr];
      if (model.RegisterFile[inst.dr] == 0) model.Z = true;
      break;
    case 2:
      model.RegisterFile[inst.dr] &= model.RegisterFile[inst.sr];
      break;
    case 3:
      model.RegisterFile[inst.dr] |= model.RegisterFile[inst.sr];
      break;
    case 4:
      model.RegisterFile[inst.dr] ^= model.RegisterFile[inst.sr];
      break; 
    case 5:
      model.DataMemory[model.IR2] = model.RegisterFile[inst.sr];
      break;
    case 6:
      if (inst.ld_imm){
        model.RegisterFile[inst.dr] = model.IR2;
      } else {
        model.RegisterFile[inst.dr] = model.DataMemory[model.RegisterFile[inst.sr]];
      }
      break;
    case 7:
      model.PC = model.IR2;
      break;
  }
}

void Print_Console(CPU& model, int i){
  std::cout << i << '\t' 
            << static_cast<int>(model.RegisterFile[0]) << '\t'
            << static_cast<int>(model.RegisterFile[1]) << '\t'
            << static_cast<int>(model.RegisterFile[2]) << '\t'
            << static_cast<int>(model.RegisterFile[3]) << '\t'
            << static_cast<int>(model.DataMemory[100]) << "\t\t"
            << static_cast<int>(model.PC) << '\n';
}

void Print_Trace(std::ostream& out, CPU& model, int i){
  out << i << '\t'
      << static_cast<int>(model.RegisterFile[0]) << '\t'
      << static_cast<int>(model.RegisterFile[1]) << '\t'
      << static_cast<int>(model.RegisterFile[2]) << '\t'
      << static_cast<int>(model.RegisterFile[3]) << '\t'
      << static_cast<int>(model.DataMemory[100]) << '\t'
      << static_cast<int>(model.PC) << '\n';
}
