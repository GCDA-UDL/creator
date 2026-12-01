# ----------------------------------------------------------------------------------------------
# Diapositiva 4 — Estructura bàsica d'un programa
# Font: CREATOR-V2.pptx · Slide 4: ESTRUCTURA BÀSICA D'UN PROGRAMA
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: addi, ecall
# CREATOR: Examples › «udl-ec2-teoria» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-teoria&example=t04
# ----------------------------------------------------------------------------------------------
# Comentari: tot el que va darrere de '#' s'ignora
.data                  # 1. ZONA DE VARIABLES GLOBALS
missatge: .string "Hola GEI"
.align 2
comptador: .word 0
.text                  # 2. ZONA D'INSTRUCCIONS (CODI)
.globl main
main:                  # Etiqueta d'entrada obligatòria
li t0, 1             # Instrucció: opcode + operands
li a7, 10            # Crida al sistema 10 (Exit)
ecall
jr ra                # Retorn net del main
