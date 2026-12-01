# ----------------------------------------------------------------------------------------------
# Penjat · Annex 4 — Exemple en CREATOR de seqüències d'escapament ANSI (colors, cursor)
# Font: Enunciat Pràctica 2 - Projecte Joc del Penjat · 8. Exemple en CREATOR · Annex 4. Seqüencies d’escapament ANSI
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: addi, auipc, ecall
# CREATOR: Examples › «udl-ec2-penjat» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-penjat&example=pj_a4
# ----------------------------------------------------------------------------------------------
.data

# Netejar pantalla i situar cursor a l'origen
netejar: .byte 27, 91, 50, 74, 27, 91, 72, 0

# Colors ANSI
vermell: .byte 27, 91, 51, 49, 109, 0
normal:  .byte 27, 91, 48, 109, 0

# Missatge
missatge: .string "Exemple de text en vermell\n"

.text
.globl main

main:
    # Netejar la pantalla
    la a0, netejar
    li a7, 4
    ecall

    # Seleccionar el color vermell
    la a0, vermell
    li a7, 4
    ecall

    # Mostrar el missatge
    la a0, missatge
    li a7, 4
    ecall

    # Restaurar el color per defecte
    la a0, normal
    li a7, 4
    ecall

    # Finalitzar el programa
    li a7, 10
    ecall
