#include <iostream>
#include <cstdint>
#include <array>
#include <vector>
#include <string>
#include <fstream>
#include <filesystem>
#include "reference.hpp"

  // output file
  // std::ofstream myfile;
  // myfile.open ("example.txt");
  // myfile << "Writing this to a file.\n";
  // myfile.close();

int main(void){
  CPU referenceModel;
  decodedInst instruction;

  std::vector<uint8_t> inputText;
  std::string outputText;

  uint8_t opcode;

  inputText = readFile("../mem/program.bin");
  int numInstructions = inputText.size();

  Init_Processor(inputText, referenceModel);
  
  for (int i = 0; i < numInstructions; i++){
    fetch(referenceModel);
    decode(referenceModel, instruction);
    execute(referenceModel, instruction);
  }

  return 0;
}

std::vector<uint8_t> readFile(const std::string& filename){
  std::ifstream file(filename, std::ios::binary);

  // get size of file
  auto fileSize = std::filesystem::file_size(filename);

  // read file
  std::vector<uint8_t> fileData(fileSize);
  file.read(reinterpret_cast<char*>(fileData.data()),fileSize); 
  return fileData;
}

void Init_Processor(std::vector<uint8_t> fileArray, CPU& model){
  model.RegisterFile.fill(0);
  model.DataMemory.fill(0);
  model.PC = model.IR1 = model.IR2 = 0;
  model.Z = false;

  int count;
  while (count < MEM_SIZE && count < fileArray.size()){
    model.InstructionMemory[count] = fileArray[count];
    count++; 
  }
}

void fetch(CPU& model){
  model.IR1 = model.InstructionMemory[model.PC];
  model.IR2 = model.InstructionMemory[model.PC];
}

void decode(CPU& model, decodedInst& inst){
  inst.opcode = model.IR1 & (0b111 << 5);
  inst.dr = model.IR1 & (0b11 << 2);
  inst.sr = model.IR1 & 0b11;
  inst.ld_direct = model.IR1 & (1 << 4);

  if (inst.opcode > 4 && inst.opcode < 7){
    model.PC += 2;
  } else if (inst.opcode == 7 && model.Z == true){
    model.PC = model.IR2;
  } else {
    model.PC++;
  }
}

void execute(CPU& model, decodedInst& inst){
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
      if (inst.ld_direct){
        model.RegisterFile[inst.dr] = model.DataMemory[model.RegisterFile[inst.sr]];
      } else {
        model.RegisterFile[inst.dr] = model.DataMemory[model.IR2];
      }
      break;
  }
}
