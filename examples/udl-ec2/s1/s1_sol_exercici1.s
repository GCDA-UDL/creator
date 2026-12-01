# ----------------------------------------------------------------------------------------------
# S1 · Solució Exercici 1 — Programació d'operacions amb registres i immediats
# Font: Sessió Pràctiques 1 · Sessió de pràctiques 1: Introducció a CREATOR i Conceptes Generals de l’Arquitectura RISC-V · Exercici 1. Programació d'operacions amb registres i immediats
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: add, addi, ecall, sub
# CREATOR: Examples › «udl-ec2-s1» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-s1&example=s1x1sol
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

    # Carreguem els valors inicials
    li t0, 20           # t0 = 20
    li t1, 8            # t1 = 8

    # Copiem el valor de t0 a t2
    mv t2, t0           # t2 = 20

    # Sumem dos registres
    add t3, t0, t1      # t3 = 20 + 8 = 28

    # Sumem una constant
    addi t4, t0, 5      # t4 = 20 + 5 = 25

    # Restem dos registres
    sub t5, t0, t1      # t5 = 20 - 8 = 12

    # Restem una constant
    addi t6, t0, -3     # t6 = 20 - 3 = 17

    # Finalitzem el programa
    li a7, 10           # Servei de finalització
    ecall               # Sol·licitem finalitzar
