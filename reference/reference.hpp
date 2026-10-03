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
  bool ld_direct;
} decodedInst;

void Init_Processor(const std::string filename, CPU& model);
std::vector<uint8_t> readFile(const std::string& filename);
void fetch(CPU& model);
void decode(CPU& model);
void execute(CPU& model);
void incrementPC(CPU& model);
