# ----------------------------------------------------------------------------------------------
# Diapositiva 38 — Crides a funcions anidades: f1 → f2 → f3 (context: imprimeix 99)
# Font: CREATOR-V2.pptx · Slide 38: CRIDES A FUNCIONS ANIDADES
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: addi, jal, jalr, lw, sw
# Nota: fragment del material envoltat amb .text / main / sortida (ecall 10) per poder-lo executar; les línies «context UdL» no són del material.
# CREATOR: Examples › «udl-ec2-teoria» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-teoria&example=t38
# ----------------------------------------------------------------------------------------------
.text
main:
    jal ra, f1          # context UdL
    li a7, 1            # imprimeix a0 (99)
    ecall
    li a7, 10
    ecall

f1:
   addi sp, sp, -4 # f1 no és fulla (crida f2)
   sw ra, 0(sp)    # Desa el ra cap al main (0x0FFFFF8)
   jal ra, f2      # Crida f2
   lw ra, 0(sp)    # Recupera el ra cap al main
   addi sp, sp, 4
   jr ra
 f2:
   addi sp, sp, -4 # f2 tampoc és fulla (crida f3)
   sw ra, 0(sp)    # Desa el ra cap a f1 (0x0FFFFF4)
   jal ra, f3      # Crida f3
   lw ra, 0(sp)    # Recupera el ra cap a f1
   addi sp, sp, 4
   jr ra
 f3:
   li a0, 99       # f3 ÉS FULLA (no crida ningú)
   jr ra           # Torna directament a f2
