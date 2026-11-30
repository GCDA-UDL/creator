# ----------------------------------------------------------------------------------------------
# Diapositiva 37 (b) — Sentinel: versió CORRECTA de max (desa i restaura s0, s1 i sp)
# Font: CREATOR-V2.pptx · Slide 37: EL VIGILANT SENTINEL DE CREATOR
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Nota: fragment del material envoltat amb .text / main / sortida (ecall 10) per poder-lo executar; les línies «context UdL» no són del material.
# CREATOR: Examples › «udl-ec2-teoria» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-teoria&example=t37b
# ----------------------------------------------------------------------------------------------
.text
main:
    li a0, 7            # context UdL: arguments
    li a1, 12
    jal ra, max
    li a7, 1            # imprimeix el màxim
    ecall
    li a7, 10
    ecall

max:
   addi sp, sp, -8 # 1. Reserva 8 bytes (per a s0 i
# s1)
   sw s0, 4(sp)    # 2. Desa s0 a la pila
   sw s1, 0(sp)    # 3. Desa s1 a la pila
   mv s0, a0
   mv s1, a1
   bge s0, s1, bigger
   mv a0, s1
   j end_max       # Salta a l'únic epíleg
 bigger:
   mv a0, s0
 end_max:
   lw s1, 0(sp)    # 4. Restaura s1 i s0
   lw s0, 4(sp)
   addi sp, sp, 8  # 5. Restaura sp (+8) i jr ra
   jr ra
