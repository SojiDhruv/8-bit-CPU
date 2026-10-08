import os
import subprocess

compile_process = subprocess.run(["g++", "reference/reference.cpp", "-o", "reference/model.out"], 
                                  capture_output=True, 
                                  text=True)

if compile_process.returncode == 0:
  run_process = subprocess.run(["reference/model.out"], capture_output=True, text=True)
  print(run_process.stdout)
else:
  print("Compilation failed:")
  print(compile_process.stderr)

# delete old verify log
filepath = "traces/verify.log"
if os.path.exists(filepath):
  os.remove(filepath)

# defining helper functions
def tokenize(file_path):
  rows = list()

  with open(file_path, "rt") as file:
    headers = file.readline().split()

    for line in file:
      values = line.split()
      rows.append(dict(zip(headers, values)))

  return headers, rows

def print_log(message):
  with open(filepath, 'a') as file:
    file.write(message + '\n')


# compare script
num_fail = 0

reference_headers, ref_dict = tokenize("traces/reference_trace.log")
tb_headers, tb_dict = tokenize("traces/rtl_trace.log")

if reference_headers != tb_headers:
  print("ERROR: Trace headers do not match")
  exit(1)

for (ref_row, tb_row) in zip(ref_dict, tb_dict):
  for field in reference_headers:
    if ref_row[field] != tb_row[field]:
      print_log(f"FAILURE: {field} is incorrect in RTL")
      num_fail += 1;

if num_fail:
  print("FAILURE: Check verify.log for more details")
else:
  print("RTL is correct!")
