#include <iostream>
#include <cstdint>
#include <array>
#include <vector>
#include <string>
#include <fstream>
#include <filesystem>
#include "reference.hpp"

int main(void){
  CPU reference_model;
  decodedInst current_instruction;

  std::vector<uint8_t> program;
  std::string trace;
  
  program = Read_File("../mem/program.bin");
  int num_instructions = program.size();

  Processor_Init(program, reference_model);

  Fetch(reference_model);
  Decode(reference_model, current_instruction);

  for (int i = 0; i < num_instructions; i++){
    Fetch(reference_model);
    Decode(reference_model, current_instruction);
    Execute(reference_model, current_instruction);
    Print_Trace(reference_model, i);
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
  inst.dr = model.IR1 & (0b11 << 2) >> 2;
  inst.sr = model.IR1 & 0b11;
  inst.ld_imm = model.IR1 & (1 << 4); // no downshift because boolean

  if (inst.opcode > 4 && inst.opcode < 7){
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

void Print_Trace(CPU& model, int i){
  std::cout << "Instruction " << i << ": " << '\n';
  std::cout << "R0: " << static_cast<int>(model.RegisterFile[0]) << '\n';
  std::cout << "R1: " << static_cast<int>(model.RegisterFile[1]) << '\n';
  std::cout << "R2: " << static_cast<int>(model.RegisterFile[2]) << '\n';
  std::cout << "R3: " << static_cast<int>(model.RegisterFile[3]) << '\n';
  std::cout << "Mem[100]: " << static_cast<int>(model.DataMemory[100]) << '\n';
  std::cout << "PC: " << static_cast<int>(model.PC) << '\n';
}