# Very simple assembly program that will cause Spike to terminate gracefully.

.text
  .global _start

_start:

  # The actual instruction I'd like to test.
  # Your code start
  li a0, 7         # n = 7
  li t0, 0         # t0 = 0
  li t1, 1         # t1 = 1
  li t2, 1         # i  = 1
  li a1, 1         # fib = 1 

  # if (n == 0) return 0
  beq a0, x0, n_is_zero  

  # if (n == 1) return 1
  beq a0, t2, end        
  
loop:
  add a1, t0, t1   # fib = t0 + t1
  add t0, x0, t1   # t0 = t1
  add t1, x0, a1   # t1 = fib
  addi t2, t2, 1   # i++
  slt t3, t2, a0
  beq t3, x0, end
  j loop            

n_is_zero:
  li a1, 0         

  # Your code end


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


