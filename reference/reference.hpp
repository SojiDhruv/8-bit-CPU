#include <cstdint>
#include <fstream>
#include <array>
#include <vector>

#define REG_SIZE 4
#define MEM_SIZE 256

typedef struct {
  std::array<uint8_t, REG_SIZE> RegisterFile;
  std::array<uint8_t, MEM_SIZE> DataMemory;
  std::array<uint8_t, MEM_SIZE> InstructionMemory; 
  uint8_t PC;
  uint8_t IR1, IR2;
  bool Z;
} CPU;

typedef struct {
  int opcode;
  int dr, sr;
  bool ld_imm;
} decodedInst;

void Processor_Init(std::vector<uint8_t> fileArray, CPU& model);
std::vector<uint8_t> Read_File(const std::string& filename);
void Fetch(CPU& model);
void Decode(CPU& model, decodedInst& inst);
void Execute(CPU& model, decodedInst& inst);

void Print_Console(CPU& model, int i);  // i is the instruction # from the file
void Print_Trace(std::ostream& out, CPU& model, int i);  // i is the instruction # from the file
