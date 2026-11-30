# ----------------------------------------------------------------------------------------------
# Llibre §3.10 (d) — Gestió de la pila · add, addi, blt, ecall, jal, jalr, lw, sw
# Font: LlibreVersio4 · 3.10. Gestió de la pila · Pas de paràmetres
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: add, addi, blt, ecall, jal, jalr, lw, sw
# CREATOR: Examples › «udl-ec2-llibre3b» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-llibre3b&example=l3_10d
# ----------------------------------------------------------------------------------------------
.text

.globl main

main:
        li a0, 5      # Calculem el sumatori des de 5 fins a 1
# (5+4+3+2+1 = 15)
        jal ra, sumatori_rec
        li a7, 10
        ecall

sumatori_rec:
        # Cas base

li t0, 1
        bgt a0, t0, recursio      # Si n > 1, entrem a la recursió
        jr ra                     # Si n <= 1, l'a0 ja val 1 i
# retornem

recursio:
        # Reserva d'espai i salvaguarda d'estat

addi sp, sp, -16
        sw ra, 12(sp)
        sw a0, 8(sp)          # Protegim el valor actual de 'N'

        # Crida recursiva

addi a0, a0, -1           # N = N - 1
        jal ra, sumatori_rec      # Crida a la subrutina

        # Restauració de context

lw t0, 8(sp)              # Recuperem el valor local de 'N'
        lw ra, 12(sp)
        addi sp, sp, 16        # Allibera el bloc de pila

        # Operació acumulativa

add a0, t0, a0            # Resultat = N actual + resultat
# acumulat a a0
        jr ra
