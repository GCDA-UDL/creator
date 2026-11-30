# ----------------------------------------------------------------------------------------------
# S1 · Exemple 3 — Aritmètica amb registres i immediats · add, addi, ecall, sub
# Font: Sessió Pràctiques 1 · Sessió de pràctiques 1: Introducció a CREATOR i Conceptes Generals de l’Arquitectura RISC-V · Exemple pràctic 3:
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: add, addi, ecall, sub
# CREATOR: Examples › «udl-ec2-s1» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-s1&example=s1e3
# ----------------------------------------------------------------------------------------------
# ==========================================
# 1. SEGMENT DE DADES
# ==========================================

.data

# No necessitem definir variables a memòria

# ==========================================
# 2. SEGMENT DE CODI
# ==========================================

.text

main:

    # Carreguem dues constants als registres
    li t0, 10           # t0 = 10
    li t1, 5            # t1 = 5

    # Copiem el contingut d'un registre
    mv t2, t0           # t2 = 10

    # Sumem dos registres
    add t3, t0, t1      # t3 = 10 + 5 = 15

    # Sumem una constant a un registre
    addi t4, t0, 3      # t4 = 10 + 3 = 13

    # Restem dos registres
    sub t5, t0, t1      # t5 = 10 - 5 = 5

    # Restem una constant amb addi
    addi t6, t0, -2     # t6 = 10 - 2 = 8

    # Finalitzem el programa
    li a7, 10
    ecall
