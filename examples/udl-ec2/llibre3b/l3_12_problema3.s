# ----------------------------------------------------------------------------------------------
# Llibre §3.12 · Problema 3 — Problema introductori 3 · add, addi, auipc, beq, ecall, lbu, sb
# Font: LlibreVersio4 · 3.12 Problemes introductoris · Pas de paràmetres
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: add, addi, auipc, beq, ecall, lbu, sb
# CREATOR: Examples › «udl-ec2-llibre3b» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-llibre3b&example=l3_12_p3
# ----------------------------------------------------------------------------------------------
# ==============================================================
# Problema 3: Transferència seqüencial de blocs de memòria
# ==============================================================

.data

matriu_origen: .byte 0x1A, 0x2B, 0x3C, 0x4D, 0x5E, 0x6F
matriu_desti:  .space 6             # Reserva de 6 bytes lliures
# inicialitzats a zero

.text

.globl main

main:
        la s0, matriu_origen            # Punter origen
        la s1, matriu_desti             # Punter destinació
        li t0, 0                        # Índex iteratiu
        li t1, 6                        # Mida del bloc a copiar (6
# bytes)

bucle_copia:
        beq t0, t1, fi_copia            # Validació del límit del
# bloc

        add t2, s0, t0                  # Adreça origen = base origen
# + índex
        add t3, s1, t0                  # Adreça destinació = base
# destinació + índex

        # Ús de lbu (Load Byte Unsigned) per evitar l'extensió de
# signe

lbu t4, 0(t2)             # Lectura del byte des de
# l'origen
        sb t4, 0(t3)              # Escriptura del byte cap a
# la destinació

        addi t0, t0, 1             # Increment del punter relatiu
        j bucle_copia

fi_copia:
        li a7, 10
        ecall
