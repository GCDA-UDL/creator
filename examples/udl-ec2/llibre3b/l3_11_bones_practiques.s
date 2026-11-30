# ----------------------------------------------------------------------------------------------
# Llibre §3.11 — Bones pràctiques: programa complet documentat
# Font: LlibreVersio4 · 3.11. Bones pràctiques de programació · Pas de paràmetres
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: add, addi, auipc, beq, bge, div, ecall, jal, jalr, lw, slli, sw
# CREATOR: Examples › «udl-ec2-llibre3b» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-llibre3b&example=l3_11
# ----------------------------------------------------------------------------------------------
# ==============================================================
# Programa: Càlcul de la mitjana aritmètica d'un vector
# Descripció: Llegeix un vector d'enters de memòria i en calcula
# la mitjana.
# ==============================================================

.data

       # 1. Definició de dades estacionals i estructures

        .align 2
vector_dades: .word 10, 20, 30, 40
mida_vector:  .word 4

.text

.globl main

# ==============================================================
# PROCEDIMENT PRINCIPAL
# ==============================================================

main:
        # Inicialització de paràmetres per a la invocació

        la a0, vector_dades         # a0 -> Punter a l'adreça
# base del vector
        la t0, mida_vector
        lw a1, 0(t0)                # a1 -> Nombre d'elements
# totals a processar

        # Transferència de control

        jal ra, calcular_mitjana

# El resultat es retorna a a0 segons l'ABI. S'omet la
# impressió per brevetat.

        # Finalització normativa del procés

li a7, 10
       ecall

# ==============================================================
# SUBRUTINA: calcular_mitjana
# Descripció: Calcula la mitjana aritmètica d'un vector de 32
# bits.
# Paràmetres:
#   a0 -> Adreça base del vector
#   a1 -> Nombre d'elements del vector
# Retorn:
#   a0 -> Valor de la mitjana
# ==============================================================

calcular_mitjana:
        # Reserva d'espai a la pila i salvaguarda de context

addi sp, sp, -16
        sw ra, 12(sp)
        sw s0, 8(sp)           # Es requereix s0 com a acumulador
# persistent

        # Lògica del procediment

li s0, 0                 # Inicialització de l'acumulador de
# sumes
        li t0, 0              # Índex logic iteratiu

bucle_suma:
        bge t0, a1, fi_suma       # Condició de parada: índex >=
# elements totals

        # Càlcul de l'adreça efectiva

slli t1, t0, 2           # Desplaçament (offset) = índex * 4
# bytes
        add t2, a0, t1            # Adreça absoluta de l'element =
# Base + Offset

        lw t3, 0(t2)               # Captura de la dada des de memòria
        add s0, s0, t3            # Acumulació matemàtica

        addi t0, t0, 1           # Increment de l'índex cap a la
# següent iteració
        j bucle_suma             # Reinici de l'avaluació del bucle

fi_suma:
        # Resolució matemàtica final: Mitjana = Sumatori / Nombre
# d'elements

div a0, s0, a1            # Assignació del resultat al
# registre de retorn a0

        # Restauració de registres i alliberament de memòria

lw s0, 8(sp)
        lw ra, 12(sp)
        addi sp, sp, 16

        jr ra                 # Retorn coordinat al procediment
# pare
