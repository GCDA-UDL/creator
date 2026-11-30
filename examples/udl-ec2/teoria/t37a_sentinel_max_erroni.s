# ----------------------------------------------------------------------------------------------
# Diapositiva 37 (a) — Sentinel: versió ERRÒNIA de max (modifica s1 sense desar-lo, no restaura s0 ni sp) — premeu Sentinel
# Font: CREATOR-V2.pptx · Slide 37: EL VIGILANT SENTINEL DE CREATOR
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Nota: fragment del material envoltat amb .text / main / sortida (ecall 10) per poder-lo executar; les línies «context UdL» no són del material.
# AVÍS: VERSIÓ ERRÒNIA A PROPÒSIT (diapositiva 37): executeu-la i mireu els avisos del Sentinel.
# CREATOR: Examples › «udl-ec2-teoria» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-teoria&example=t37a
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
   addi sp, sp, -8 # Reserva 8 bytes
   sw s0, 0(sp)    # Desa s0, però NO desa s1
   mv s0, a0
   mv s1, a1       # ERROR 1: Modifica s1 sense
# desar-lo
   bge s0, s1, bigger
   mv a0, s1
   jr ra           # ERROR 2: Surt sense restaurar s0
# ni sp
 bigger:
   mv a0, s0
   jr ra           # ERROR 3: Deixa sp desplaçat (-8)
