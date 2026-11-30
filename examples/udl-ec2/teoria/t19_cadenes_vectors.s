# ----------------------------------------------------------------------------------------------
# Diapositiva 19 — Representació de cadenes i vectors en RAM (.align 2 afegit abans de .word)
# Font: CREATOR-V2.pptx · Slide 19: REPRESENTACIÓ DE CADENES I VECTORS EN RAM
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Nota: fragment del material envoltat amb .text / main / sortida (ecall 10) per poder-lo executar; les línies «context UdL» no són del material.
# Errata E6 corregida: `.word` després d'un `.string` necessita `.align 2`.
# CREATOR: Examples › «udl-ec2-teoria» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-teoria&example=t19
# ----------------------------------------------------------------------------------------------
.data
cad: .string "Hola"
# Bytes a RAM (ASCII en Hexadecimal):
# 'H'  'o'  'l'  'a'  '\0'
#  48   6F   6C   61   00  (Ocupa 5 bytes!)
# int v1[5] = {1, 2, 3, 4, 5}; (5 * 4B = 20B)
.align 2
v1: .word 1, 2, 3, 4, 5
# int v2[10]; (10 enters * 4B = 40 bytes buits)
v2: .zero 40
# char buffer[32]; (32 caràcters * 1B = 32B)
buffer: .zero 32
.text
main:

    li a7, 10
    ecall
