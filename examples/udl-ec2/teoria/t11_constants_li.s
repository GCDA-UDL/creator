# ----------------------------------------------------------------------------------------------
# Diapositiva 11 — Carregar constants: li i el límit de 12 bits (errata 0xC0FFEE01 corregida)
# Font: CREATOR-V2.pptx · Slide 11: CARREGAR CONSTANTS (LI I EL LÍMIT DE 12 BITS)
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Nota: fragment del material envoltat amb .text / main / sortida (ecall 10) per poder-lo executar; les línies «context UdL» no són del material.
# Errata E5 corregida: la diapositiva escriu 0xCOFFEE01 amb la lletra O.
# CREATOR: Examples › «udl-ec2-teoria» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-teoria&example=t11
# ----------------------------------------------------------------------------------------------
.text
main:
# 1. Constant petita (entre -2048 i +2047)
# Cap dins dels 12 bits d'un sol 'addi':
li t0, 100
# Es tradueix a: addi t0, x0, 100 (1 instrucció)
# 2. Constant gran (fora del rang de 12 bits)
li t5, 0xC0FFEE01
# Es tradueix automàticament a 2 instruccions:
# lui  t5, 790527     (carrega els 20 bits alts)
# addi t5, t5, -511   (suma els 12 bits baixos)
    li a7, 10
    ecall
