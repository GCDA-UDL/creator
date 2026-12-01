# ----------------------------------------------------------------------------------------------
# S2 · Exercici 2 (dades) — Dades de partida de l'exercici: accés i modificació de vectors
# Font: Sessió Pràctiques 2 · Sessió de pràctiques 2: Gestió de Variables en Memòria RAM i Entrada/Sortida · Exercici 2. Accés i modificació de vectors
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: addi, ecall
# Nota: fragment del material envoltat amb .text / main / sortida (ecall 10) per poder-lo executar; les línies «context UdL» no són del material.
# CREATOR: Examples › «udl-ec2-s2» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-s2&example=s2x2
# ----------------------------------------------------------------------------------------------
.data
valors: .word 5, 10, 15, 0

lletres: .byte 65, 66, 67, 68
.text
main:

    li a7, 10
    ecall
