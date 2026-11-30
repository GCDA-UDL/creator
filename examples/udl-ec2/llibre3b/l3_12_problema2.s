# ----------------------------------------------------------------------------------------------
# Llibre §3.12 · Problema 2 — Problema introductori 2 · add, addi, auipc, beq, bge, ecall, lw, slli
# Font: LlibreVersio4 · 3.12 Problemes introductoris · Pas de paràmetres
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: add, addi, auipc, beq, bge, ecall, lw, slli
# CREATOR: Examples › «udl-ec2-llibre3b» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-llibre3b&example=l3_12_p2
# ----------------------------------------------------------------------------------------------
# ==============================================================
# Problema 2: Filtratge i sumatori iteratiu sobre un vector
# ==============================================================

.data

.align 2

vector_valors: .word -5, 10, -2, 40, 15
mida_vector:   .word 5

.text

.globl main

main:
        la s0, vector_valors         # Punter a l'adreça base del
# vector
        la t0, mida_vector
        lw s1, 0(t0)                    # Límit d'iteracions (5
# elements)

        li t0, 0                        # Índex iteratiu (i = 0)
        li t1, 0                        # Acumulador del sumatori
# (Resultat)

bucle_filtre:
        bge t0, s1, fi_filtre           # Condició de parada:
# índex >= mida del vector

        # Càlcul de l'adreça efectiva per a estructures de 32 bits

slli t2, t0, 2                  # Desplaçament = índex * 4
        add t3, s0, t2                  # Adreça absoluta de
# l'element actual

        lw t4, 0(t3)                    # Captura de l'element cap al
# registre t4

        # Avaluació de la condició (Inversió lògica)

blez t4, seguent_iteracio       # Si el valor és <= 0, saltem
# l'acumulació
        add t1, t1, t4                  # Acumulació matemàtica dels
# positius

seguent_iteracio:
        addi t0, t0, 1                  # Increment de l'índex
        j bucle_filtre                  # Reinici del bucle

fi_filtre:
        li a7, 10
        ecall
