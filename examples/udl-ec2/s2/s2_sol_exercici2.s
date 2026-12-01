# ----------------------------------------------------------------------------------------------
# S2 · Solució Exercici 2 — Accés i modificació de vectors
# Font: Sessió Pràctiques 2 · Sessió de pràctiques 2: Gestió de Variables en Memòria RAM i Entrada/Sortida · Solució de l'exercici 2. Accés i modificació de vectors
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: add, addi, auipc, ecall, lbu, lw, sb, sw
# CREATOR: Examples › «udl-ec2-s2» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-s2&example=s2x2sol
# ----------------------------------------------------------------------------------------------
# ==========================================
# 1. SEGMENT DE DADES
# ==========================================

.data

valors:     .word 5, 10, 15, 0
lletres:    .byte 65, 66, 67, 68

# ==========================================
# 2. SEGMENT DE CODI
# ==========================================

.text

main:
    # Carreguem l'adreça del vector valors
    la t0, valors

    # Llegim el segon i el tercer element
    lw t1, 4(t0)        # t1 = 10
    lw t2, 8(t0)        # t2 = 15

    # Calculem la suma
    add t3, t1, t2      # t3 = 25

    # Desem el resultat al quart element
    sw t3, 12(t0)       # valors[3] = 25

    # Carreguem l'adreça del vector lletres
    la t4, lletres

    # Llegim el primer caràcter
    lbu t5, 0(t4)       # t5 = 65 ('A')

    # Incrementem el codi ASCII
    addi t5, t5, 1      # t5 = 66 ('B')

    # Modifiquem el tercer element
    sb t5, 2(t4)        # lletres[2] = 'B'

    # Finalitzem el programa
    li a7, 10
    ecall
