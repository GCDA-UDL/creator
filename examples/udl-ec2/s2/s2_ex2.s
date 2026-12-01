# ----------------------------------------------------------------------------------------------
# S2 · Exemple 2 — Càrrega i emmagatzematge de dades amb desplaçament (lw/sw)
# Font: Sessió Pràctiques 2 · Sessió de pràctiques 2: Gestió de Variables en Memòria RAM i Entrada/Sortida · Exemple pràctic 3. Càrrega i emmagatzematge de dades (ús del desplaçament).
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: addi, auipc, ecall, lw, sw
# CREATOR: Examples › «udl-ec2-s2» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-s2&example=s2e2
# ----------------------------------------------------------------------------------------------
# ==========================================
# 1. SEGMENT DE DADES
# ==========================================

.data

# Vector de tres enters de 32 bits
valors: .word 100, 200, 300

# ==========================================
# 2. SEGMENT DE CODI
# ==========================================

.text

main:
    # Carreguem l'adreça base del vector
    la s0, valors

    # Llegim els tres elements del vector
    lw t0, 0(s0)        # t0 = 100 (primer element)
    lw t1, 4(s0)        # t1 = 200 (segon element)
    lw t2, 8(s0)        # t2 = 300 (tercer element)

    # Sobreescrivim el tercer element
    sw t1, 8(s0)        # valors[2] = 200

    # Finalitzem el programa
    li a7, 10
    ecall
