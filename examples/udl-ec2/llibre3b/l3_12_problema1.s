# ----------------------------------------------------------------------------------------------
# Llibre §3.12 · Problema 1 — Problema introductori 1 · addi, auipc, ecall, lw, slli, sw
# Font: LlibreVersio4 · 3.12 Problemes introductoris · Pas de paràmetres
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: addi, auipc, ecall, lw, slli, sw
# CREATOR: Examples › «udl-ec2-llibre3b» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-llibre3b&example=l3_12_p1
# ----------------------------------------------------------------------------------------------
# ==============================================================
# Problema 1: Actualització aritmètica d'una variable a memòria
# ==============================================================

.data

.align 2
sensor_lectura: .word 25        # Variable inicial (32 bits)

.text

.globl main

main:
       # Càrrega de dades (Load)

        la t0, sensor_lectura       # Resolució de l'adreça base
# de la variable
        lw t1, 0(t0)                    # Captura del valor 25 des de
# la memòria cap a t1

        # Lògica aritmeticològica (ALU)
        # Multiplicació per 8 optimitzada mitjançant desplaçament
# lògic de 3 bits (2^3)

slli t1, t1, 3

        # Emmagatzematge de dades (Store)

sw t1, 0(t0)              # Actualització del valor a la
# memòria (ara val 200)

        # Finalització del procés

li a7, 10
        ecall
