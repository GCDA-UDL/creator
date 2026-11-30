# ----------------------------------------------------------------------------------------------
# S1 · Exemple 1 — Estructura d'un programa: .data, .text, la/lw/sw i sortida amb ecall 10
# Font: Sessió Pràctiques 1 · Sessió de pràctiques 1: Introducció a CREATOR i Conceptes Generals de l’Arquitectura RISC-V · Exemple pràctic 1:
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: addi, auipc, ecall, lw, sw
# CREATOR: Examples › «udl-ec2-s1» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-s1&example=s1e1
# ----------------------------------------------------------------------------------------------
# ==========================================
# 1. SEGMENT DE DADES (Directives i Etiquetes)
# ==========================================

.data

# Definim una variable de 32 bits amb el valor 10
numero:     .word 10

# Definim una variable per desar una còpia
copia:      .word 0

# ==========================================
# 2. SEGMENT DE CODI (Instruccions I Lògica
# ==========================================

.text

main:

    # Llegim el valor de la variable numero
    la t0, numero       # Carreguem l'adreça de numero
    lw t1, 0(t0)        # Llegim el valor de memòria

    # Escrivim el valor a la variable copia
    la t2, copia        # Carreguem l'adreça de copia
    sw t1, 0(t2)        # Desem el valor a memòria

    # Finalitzem el programa
    # Indiquem al simulador que el programa ha acabat
    li a7, 10           # Carreguem el codi del servei de sortida
    ecall               # Sol·licitem la finalització del programa
