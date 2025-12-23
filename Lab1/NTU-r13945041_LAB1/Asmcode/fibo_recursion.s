# Very simple assembly program that will cause Spike to terminate gracefully.

.text
  .global _start

_start:
  # Your code start
  li a0, 4
  jal ra, fib
  mv a1, a0
  j end

.global fib
fib:
  addi sp, sp, -12
  sw ra, 8(sp)
  sw a0, 4(sp)

  li t0, 2
  blt a0, t0, base_case

  addi a0, a0, -1
  jal ra, fib
  sw a0, 0(sp)

  lw a0, 4(sp)
  addi a0, a0, -2
  jal ra, fib

  lw t1, 0(sp)
  add a0, t1, a0
  j epilogue
base_case:
  nop 

epilogue:
  lw ra, 8(sp)
  addi sp, sp, 12
  jalr zero, ra, 0
  
  # Write the value 1 to tohost, telling Spike to quit with an exit code of 0.
end:
  li t0, 1
  la t1, tohost
  sw t0, 0(t1)

  # Spin until Spike terminates the simulation.
  1: j 1b

# Expose tohost and fromhost to Spike so we can communicate with it.
.data
  .global tohost
tohost:   .dword 0
  .global fromhost
fromhost: .dword 0
