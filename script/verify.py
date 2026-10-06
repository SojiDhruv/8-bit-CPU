import os

# delete old verify log
filepath = "../traces/verify.log"
if os.path.exists(filepath):
  os.remove(filepath)

# defining helper functions
def tokenize(file_path):
  tokens = list()

  with open(file_path, "rt") as file:
    for single_line in file:
      single_line = single_line.rstrip('\n')
      split_line = single_line.split()
      tokens.append(split_line)

  return tokens


def print_log(message):
  if os.path.exists(filepath):
    mode = 'a'
  else:
    mode = 'w'
  
  with open(filepath, mode) as file:
    file.write(message + '\n')


# compare script
num_fail = 0

reference_tokens = tokenize("../traces/reference_trace.log")
tb_tokens = tokenize("../traces/tb_trace.log")

# row is the same as inst#
for (ref_row, tb_row) in zip(reference_tokens[1:], tb_tokens[1:]):
  for index, (ref_elem, tb_elem) in enumerate(zip(ref_row, tb_row)):
    
      if 1 <= index <= 4:
        if int(ref_elem) != int(tb_elem):
          print_log(f"FAILURE: Register R{index - 1} is not correct in RTL.")
          num_fail += 1

      if index == 5:
        if int(ref_elem) != int(tb_elem):
          print_log(f"FAILURE: MEM[100] is not correct in RTL")
          num_fail += 1

      if index == 6:
        if int(ref_elem) != int(tb_elem):
          print_log(f"FAILURE: PC is not correct in RTL")
          num_fail += 1

if num_fail:
  print("FAILURE: Check verify.log for more details")
else:
  print("RTL is correct!")

num = 4

print_log(f"test")
print_log(f"working?")
print_log(f"because i cant test {num}")
