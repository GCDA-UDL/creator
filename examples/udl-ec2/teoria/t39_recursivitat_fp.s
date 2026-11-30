# ----------------------------------------------------------------------------------------------
# Diapositiva 39 — Recursivitat i punter de marc fp/s0: factorial (context: n = 5 → imprimeix 120)
# Font: CREATOR-V2.pptx · Slide 39: RECURSIVITAT I PUNTER DE MARC (FP / S0)
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: addi, beq, bge, jalr, lw, sw
# Nota: fragment del material envoltat amb .text / main / sortida (ecall 10) per poder-lo executar; les línies «context UdL» no són del material.
# CREATOR: Examples › «udl-ec2-teoria» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-teoria&example=t39
# ----------------------------------------------------------------------------------------------
.text
main:
    li a0, 5            # context UdL: n
    jal ra, factorial
    li a7, 1            # imprimeix 120
    ecall
    li a7, 10
    ecall

# int factorial(int n) { if (n < 2) return 1; return n * factorial(n-1); }
 factorial:
   addi sp, sp, -12     # Reserva 12B (ra, fp i el paràmetre n)
   sw ra, 8(sp)         # Desa adreça de retorn
   sw fp, 4(sp)         # Desa el Frame Pointer (s0)
   addi fp, sp, 4       # Nou fp apunta al marc actual
li t0, 2
   bge a0, t0, b_else   # Si n >= 2, cas recursiu
   li a0, 1             # Cas base (n < 2): retorna 1
   j b_end
b_else:
   sw a0, -4(fp)        # Desa 'n' actual a la pila (0(sp)
   addi a0, a0, -1      # Prepara argument: n - 1
   jal ra, factorial    # Crida recursiva: a0 = factorial(n-1)
   lw t1, -4(fp)        # Recupera el valor 'n' de la pila
   mul a0, a0, t1       # a0 = factorial(n-1) * n
 b_end:
   lw ra, 8(sp)
   lw fp, 4(sp)
   addi sp, sp, 12
   jr ra
