# ----------------------------------------------------------------------------------------------
# S1 · Exemple 4 — Operacions lògiques bit a bit · addi, and, andi, ecall, or, ori, xor, xori
# Font: Sessió Pràctiques 1 · Sessió de pràctiques 1: Introducció a CREATOR i Conceptes Generals de l’Arquitectura RISC-V · Exemple pràctic 4:
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: addi, and, andi, ecall, or, ori, xor, xori
# CREATOR: Examples › «udl-ec2-s1» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-s1&example=s1e4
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

    # Carreguem dos valors als registres
    li t0, 12           # 1100 en binari
    li t1, 10           # 1010 en binari

    # Operacions lògiques entre registres
    and t2, t0, t1      # 1100 AND 1010 = 1000 (8)
    or  t3, t0, t1      # 1100 OR  1010 = 1110 (14)
    xor t4, t0, t1      # 1100 XOR 1010 = 0110 (6)

    # Operacions lògiques amb immediats
    andi t5, t0, 4      # 1100 AND 0100 = 0100 (4)
    ori  t6, t0, 2      # 1100 OR  0010 = 1110 (14)
    xori t1, t0, 4      # 1100 XOR 0100 = 1000 (8)

    # Finalitzem el programa
    li a7, 10
    ecall
