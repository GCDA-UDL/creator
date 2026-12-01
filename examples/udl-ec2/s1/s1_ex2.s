# ----------------------------------------------------------------------------------------------
# S1 · Exemple 2 — Càrrega i desat d'una variable pas a pas (la, lw, sw) — vegeu el camí de dades
# Font: Sessió Pràctiques 1 · Sessió de pràctiques 1: Introducció a CREATOR i Conceptes Generals de l’Arquitectura RISC-V · Exemple pràctic 2:
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: addi, auipc, ecall, lw, sw
# CREATOR: Examples › «udl-ec2-s1» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-s1&example=s1e2
# ----------------------------------------------------------------------------------------------
# ==========================================
# 1. SEGMENT DE DADES
# ==========================================

.data

numero:     .word 25
copia:      .word 0

# ==========================================
# 2. SEGMENT DE CODI
# ==========================================

.text

main:

    # Llegim el valor de la variable numero
    la t0, numero       # Carreguem l'adreça de numero
    lw t1, 0(t0)        # Llegim el valor de memòria

    # Copiem el valor a la variable copia
    la t2, copia        # Carreguem l'adreça de copia
    sw t1, 0(t2)        # Escrivim el valor a memòria

    # Finalitzem el programa
    li a7, 10           # Servei de finalització
    ecall               # Sol·licitem finalitzar
