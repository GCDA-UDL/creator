# ----------------------------------------------------------------------------------------------
# S2 · Exemple 3 — Càrrega de bytes amb signe i sense signe (lb/lbu)
# Font: Sessió Pràctiques 2 · Sessió de pràctiques 2: Gestió de Variables en Memòria RAM i Entrada/Sortida · Exemple pràctic 3. Càrrega de bytes amb signe i sense signe
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: addi, auipc, ecall, lb, lbu
# CREATOR: Examples › «udl-ec2-s2» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-s2&example=s2e3
# ----------------------------------------------------------------------------------------------
# ==========================================
# 1. SEGMENT DE DADES
# ==========================================

.data

# Dos valors emmagatzemats en un byte
valors: .byte 100, 200

# ==========================================
# 2. SEGMENT DE CODI
# ==========================================

.text

main:
    # Carreguem l'adreça base
    la t0, valors

    # Llegim el primer byte (100)
    lb  t1, 0(t0)       # t1 = 100
    lbu t2, 0(t0)       # t2 = 100

    # Llegim el segon byte (200)
    lb  t3, 1(t0)       # t3 = -56
    lbu t4, 1(t0)       # t4 = 200

    # Finalitzem el programa
    li a7, 10
    ecall
