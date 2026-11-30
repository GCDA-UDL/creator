# ----------------------------------------------------------------------------------------------
# Penjat · Annex 1 — Dibuixa_penjat: dibuix del penjat al terminal amb seqüències ANSI (Run i mireu el terminal)
# Font: Enunciat Pràctica 2 - Projecte Joc del Penjat · Pràctica 2: Projecte Joc del Penjat · Annex 1. Codi del programa “Dibuixa_penjat”
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: addi, auipc, beq, ecall, jal, jalr, lbu, lw, sw
# CREATOR: Examples › «udl-ec2-penjat» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-penjat&example=pj_a1
# ----------------------------------------------------------------------------------------------
.data

# Seqüència ANSI per netejar la pantalla
clear_ansi: .string "\033[2J\033[H"

# Seqüències ANSI per definir els colors
col_brown: .string "\033[33m"
col_red:   .string "\033[31m"
col_blue:  .string "\033[34m"
col_reset: .string "\033[0m"

# Figura completa del penjat
# @ = color groc
# # = color vermell
# ~ = color blau
# & = restaurar el color

figura: .string "@  +---+\n  |   |\n  #O@   |\n #/~|#\\@  |\n ~/ \\@  |\n=========&\n"

.text
.globl main

main:
    # Netejar la pantalla
    la a0, clear_ansi
    li a7, 4
    ecall

    # Carregar l'adreça del dibuix
    la a0, figura

    # Cridar el procediment que dibuixa el penjat
    jal ra, dibuixa

    # Finalitzar el programa
    li a7, 10
    ecall

# ---------------------------------------------------------
# Procediment: dibuixa
#
# Recorre la cadena de la figura i imprimeix els caràcters.
# Interpreta els marcadors especials per aplicar colors.
#
# Entrada:
#   a0 = adreça de la cadena que conté el dibuix
# ---------------------------------------------------------

dibuixa:
    addi sp, sp, -16
    sw ra, 12(sp)
    sw s0, 8(sp)

    # Guardar l'adreça de la figura
    mv s0, a0

bucle_dibuix:
    # Llegir el caràcter actual
    lbu a0, 0(s0)

    # Comprovar si s'ha arribat al final de la cadena
    beqz a0, fi_dibuix

    # Comprovar els marcadors de color
    li t1, 64           # '@'
    beq a0, t1, color_brown

    li t1, 35           # '#'
    beq a0, t1, color_red

    li t1, 126          # '~'
    beq a0, t1, color_blue

    li t1, 38           # '&'
    beq a0, t1, color_reset

    # Mostrar un caràcter normal
    li a7, 11
    ecall
    j seguent_caracter

color_brown:
    la a0, col_brown
    li a7, 4
    ecall
    j seguent_caracter

color_red:
    la a0, col_red
    li a7, 4
    ecall
    j seguent_caracter

color_blue:
    la a0, col_blue
    li a7, 4
    ecall
    j seguent_caracter

color_reset:
    la a0, col_reset
    li a7, 4
    ecall

seguent_caracter:
    # Avançar al caràcter següent
    addi s0, s0, 1
    j bucle_dibuix

fi_dibuix:
    # Restaurar els registres
    lw s0, 8(sp)
    lw ra, 12(sp)
    addi sp, sp, 16

    # Retornar al programa principal
    jr ra
